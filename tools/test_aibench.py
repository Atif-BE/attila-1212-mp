"""Tests for tools/aibench.py: log parsing, verdicts and the install/restore bookkeeping (no game needed).
Run: python -m unittest discover -s tools -p "test_*.py"."""
import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import aibench  # noqa: E402

BASE_LOG = """\
12:00:00 [aitest] goal handler set
12:00:00 [aitest] war handler set
12:00:01 [aitest] autopilot: run base_a, player mk_fact_hre, first turn 3, 3 turns
12:01:00 [aitest] declare_war: turn 3 mk_fact_denmark on mk_fact_sweden, caller 0xC6DD74 (deal (AI or player))
12:01:01 [aitest] declare_war: turn 3 mk_fact_poland on mk_fact_sweden, caller 0xC6DD74 (deal (AI or player))
12:01:02 [aitest] declare_war: turn 3 mk_fact_hre on mk_fact_france, caller 0xC6DD74 (deal (AI or player))
12:01:03 [aitest] declare_war: turn 4 mk_fact_lithuania on mk_fact_poland, caller 0xADD2A0 (command (force_declare_war or a player))
12:02:00 [aitest] goalstats: turn 3 seen 400 removed 0 empty_owner 0 empty_target 3 answering 20 gens 1:50/0,17:30/1,4:10/2
12:03:00 [aitest] goalstats: turn 4 seen 380 removed 0 empty_owner 1 empty_target 0 answering 10 gens 1:40/0,17:20/0
12:03:01 [aitest] autopilot: pressed button_autoresolve (turn 4)
"""

PROTECT_LOG = """\
12:00:00 [aitest] goal handler set
12:00:00 [aitest] war handler set
12:00:01 [aitest] autopilot: run protect, player mk_fact_hre, first turn 3, 3 turns
12:01:03 [aitest] declare_war: turn 4 mk_fact_lithuania on mk_fact_poland, caller 0xADD2A0 (command)
12:02:00 [aitest] goalstats: turn 3 seen 400 removed 12 empty_owner 0 empty_target 0 answering 20 gens 1:50/0
"""

MARKS = [(5.0, "loaded base_a"), (20.0, "player mk_fact_hre"), (20.5, "turn 3"), (23.0, "end 3"), (83.0, "turn 4"),
         (86.0, "end 4"), (176.0, "turn 5"), (177.0, "done")]


def run(marks=MARKS, exited=True, killed=None, plan=None):
    return {"name": "x", "plan": plan or {}, "marks": marks, "exited_by_itself": exited, "killed": killed, "seconds": 180}


class Parsing(unittest.TestCase):
    def test_parse_log(self):
        log = aibench.parse_log(BASE_LOG)
        self.assertEqual(log["player"], "mk_fact_hre")
        self.assertEqual(log["first_turn"], 3)
        self.assertEqual(len(log["wars"]), 4)
        self.assertEqual(log["wars"][0], (3, "mk_fact_denmark", "mk_fact_sweden", "0xC6DD74"))
        self.assertEqual(log["stats"][0]["gens"][17], (30, 1))
        self.assertEqual(log["stats"][1]["empty_owner"], 1)
        self.assertTrue(log["goal_handler"] and log["war_handler"])
        self.assertEqual(log["pressed"], ["button_autoresolve (turn 4)"])
        self.assertEqual(log["errors"], [])

    def test_lines_without_the_prefix_are_ignored(self):
        self.assertEqual(aibench.parse_log("declare_war: turn 1 a on b, caller 0x1\nrandom")["wars"], [])

    def test_errors_are_collected(self):
        log = aibench.parse_log("1 [aitest] autopilot: turn start error boom\n".replace("1 ", "12:00:00 "))
        self.assertEqual(log["errors"], ["autopilot: turn start error boom"])

    def test_turn_times(self):
        self.assertEqual(aibench.turn_times(MARKS), [60.0, 90.0])
        self.assertEqual(aibench.turns_played(MARKS), 2)


class Verdicts(unittest.TestCase):
    def setUp(self):
        self.base = aibench.parse_log(BASE_LOG)

    def test_probe_pass(self):
        self.assertEqual(aibench.verdict_probe(run(), self.base)[0], "PASS")

    def test_probe_fails_without_load_or_quit(self):
        v, problems = aibench.verdict_probe(run(marks=[], exited=False, killed="no 'loaded' mark"), aibench.parse_log(""))
        self.assertEqual(v, "FAIL")
        self.assertTrue(any("loaded" in p for p in problems))
        self.assertTrue(any("handlers" in p for p in problems))

    def test_probe_fails_on_twase_errors(self):
        log = aibench.parse_log(BASE_LOG)
        log["twase_errors"] = aibench.twase_errors(
            "[2026-11-09 14:32:27.933] [TWASE] [error] [CampaignAI] the war declared handler failed: x\n"
            "[2026-11-09 14:32:28.000] [TWASE] [info] fine\n"
            "[2026-11-09 16:59:50.065] [TWASE] [error] Could not detach the hook for the lua print hook. Detour error code: 487\n")
        self.assertEqual(log["twase_errors"], ["[CampaignAI] the war declared handler failed: x"])
        v, problems = aibench.verdict_probe(run(), log)
        self.assertEqual(v, "FAIL")
        self.assertIn("TWASE error", problems[0])

    def test_goals(self):
        v, notes = aibench.verdict_goals(self.base)
        self.assertEqual(v, "PASS")
        self.assertIn("780 goals", notes[0])

    def test_goals_fail_on_empty_targets(self):
        log = aibench.parse_log("12:00:00 [aitest] goalstats: turn 3 seen 100 removed 0 empty_owner 0 empty_target 50 "
                                "answering 0 gens 1:50/50\n")
        self.assertEqual(aibench.verdict_goals(log)[0], "FAIL")

    def test_goals_without_war_generators_is_inconclusive(self):
        log = aibench.parse_log("12:00:00 [aitest] goalstats: turn 3 seen 10 removed 0 empty_owner 0 empty_target 0 "
                                "answering 0 gens 5:10/0\n")
        self.assertEqual(aibench.verdict_goals(log)[0], "INCONCLUSIVE")

    def test_determinism(self):
        self.assertEqual(aibench.verdict_same_wars(self.base, aibench.parse_log(BASE_LOG), "x")[0], "PASS")
        v, notes = aibench.verdict_same_wars(self.base, aibench.parse_log(PROTECT_LOG), "x")
        self.assertEqual(v, "FAIL")
        self.assertIn("first difference at #0", notes[0])

    def test_pick_protect_target_skips_the_player_and_commands(self):
        self.assertEqual(aibench.pick_protect_target(self.base), "mk_fact_sweden")
        self.assertIsNone(aibench.pick_protect_target(aibench.parse_log(PROTECT_LOG)))

    def test_protect_pass(self):
        v, notes = aibench.verdict_protect(self.base, aibench.parse_log(PROTECT_LOG), "mk_fact_sweden")
        self.assertEqual(v, "PASS")
        self.assertIn("2 AI deal-path declare_war on it in base_a, 0 with protect", notes[0])

    def test_protect_fails_when_nothing_was_removed(self):
        self.assertEqual(aibench.verdict_protect(self.base, self.base, "mk_fact_sweden")[0], "FAIL")

    def test_protect_partial(self):
        prot = aibench.parse_log(PROTECT_LOG + "12:05:00 [aitest] declare_war: turn 5 mk_fact_denmark on mk_fact_sweden, "
                                 "caller 0xC6DD74 (deal)\n")
        self.assertEqual(aibench.verdict_protect(self.base, prot, "mk_fact_sweden")[0], "PARTIAL")

    def test_protect_without_target(self):
        self.assertEqual(aibench.verdict_protect(self.base, None, None)[0], "INCONCLUSIVE")

    def test_freeze(self):
        still = aibench.parse_log(
            "12:00:00 [aitest] freeze: turn 3 mk_fact_x characters 4 forces 2 units 30 moved 0\n"
            "12:01:00 [aitest] freeze: turn 4 mk_fact_x characters 4 forces 2 units 30 moved 0\n")
        self.assertEqual(aibench.verdict_freeze(still, run())[0], "PASS")
        moving = aibench.parse_log(
            "12:00:00 [aitest] freeze: turn 3 mk_fact_x characters 4 forces 2 units 30 moved 0\n"
            "12:01:00 [aitest] freeze: turn 4 mk_fact_x characters 4 forces 2 units 31 moved 2\n")
        self.assertEqual(aibench.verdict_freeze(moving, run())[0], "FAIL")
        self.assertEqual(aibench.verdict_freeze(aibench.parse_log(""), run())[0], "FAIL")

    def test_overhead(self):
        v, notes = aibench.verdict_overhead(run(), run(), self.base, aibench.parse_log(BASE_LOG))
        self.assertEqual(v, "PASS")
        self.assertTrue(any("mean 75.0 s vs 75.0 s" in n for n in notes))

    def test_plans(self):
        self.assertEqual(aibench.plan_for("probe", 6, None), {"turns": 2})
        self.assertEqual(aibench.plan_for("protect", 6, self.base)["protect"], "mk_fact_sweden")
        self.assertEqual(aibench.plan_for("protect", 6, None)["protect"], "")
        self.assertEqual(aibench.plan_for("freeze", 6, None), {"turns": 4, "freeze": "auto"})
        self.assertEqual(aibench.plan_for("nogoal", 6, None)["goal_handler"], 0)

    def test_summary(self):
        results = {"base_a": run(plan={"turns": 3}), "protect": run(plan={"turns": 3, "protect": "mk_fact_sweden"})}
        logs = {"base_a": self.base, "protect": aibench.parse_log(PROTECT_LOG)}
        text, rows = aibench.summarize(results, logs, "protect")
        self.assertIn("| 0.2 protect | PASS |", text)
        self.assertIn("| 0.3 goals | PASS |", text)

    def test_summary_notes_a_skipped_protect_run(self):
        text, _ = aibench.summarize({"base_a": run()}, {"base_a": aibench.parse_log(PROTECT_LOG)}, "protect")
        self.assertIn("| 0.2 protect | INCONCLUSIVE |", text)


class Strategist(unittest.TestCase):
    LOG = ("2026-11-09 19:00:00 [strategist] v0.1.0 loaded\n"
           "2026-11-09 19:00:30 [strategist] v0.1.0 started, campaign main_attila_1, controlling mk_fact_hre, mk_fact_france\n"
           "2026-11-09 19:00:30 [strategist] turn 1: asked the bridge about 2 factions\n"
           "2026-11-09 19:00:33 [strategist] mk_fact_hre, turn 1: Pressing the war on mk_fact_bavaria.\n"
           "2026-11-09 19:00:33 [strategist]   prioritize_target mk_fact_bavaria: done\n"
           "2026-11-09 19:00:33 [strategist]   declare_war mk_fact_poland: refused, already declared a war this turn\n")

    def test_pass(self):
        log = aibench.parse_strategist_log(self.LOG)
        self.assertEqual(len(log["responses"]), 1)
        self.assertEqual(log["actions"][0], ("prioritize_target", "mk_fact_bavaria", "done"))
        v, notes = aibench.verdict_strategist(log, run())
        self.assertEqual(v, "PASS")
        self.assertIn("1 actions applied, 1 refused, 0 errors", notes[1])

    def test_fail_on_errors_or_not_started(self):
        log = aibench.parse_strategist_log(self.LOG + "2026-11-09 19:01:00 [strategist] timer error: boom\n")
        self.assertEqual(aibench.verdict_strategist(log, run())[0], "FAIL")
        not_started = "2026-11-09 19:00:00 [strategist] this TWASE has no campaign AI hooks: not started\n"
        self.assertEqual(aibench.verdict_strategist(aibench.parse_strategist_log(not_started), run())[0], "FAIL")


class Restore(unittest.TestCase):
    def test_changes_are_undone(self):
        with tempfile.TemporaryDirectory() as tmp:
            backup = os.path.join(tmp, "backup")
            game = os.path.join(tmp, "game")
            os.makedirs(os.path.join(game, "mods", "other"))
            existing = os.path.join(game, "TWASE.dll")
            with open(existing, "w") as f:
                f.write("old")
            src = os.path.join(tmp, "new.dll")
            with open(src, "w") as f:
                f.write("new")
            with mock.patch.object(aibench, "BACKUP", backup), mock.patch.object(aibench, "PARKED", os.path.join(game, "parked")):
                c = aibench.Changes()
                c.put_file(src, existing)
                c.write_file(os.path.join(game, "plan.txt"), "turns=2\n")
                c.park_dir(os.path.join(game, "mods", "other"))
                c.make_dir(os.path.join(game, "mods", "twase_aitest"))
                c.keep(existing)
                with open(existing, "w") as f:  # the game changes a kept file
                    f.write("changed")
                self.assertTrue(aibench.restore())
                with open(existing) as f:
                    self.assertEqual(f.read(), "old")
                self.assertFalse(os.path.exists(os.path.join(game, "plan.txt")))
                self.assertTrue(os.path.isdir(os.path.join(game, "mods", "other")))
                self.assertFalse(os.path.exists(os.path.join(game, "mods", "twase_aitest")))
                self.assertFalse(os.path.exists(os.path.join(game, "parked")))
                self.assertFalse(aibench.restore())


class Packs(unittest.TestCase):
    def test_test_packs_are_left_out(self):
        with tempfile.TemporaryDirectory() as tmp:
            with open(os.path.join(tmp, "used_mods.txt"), "w") as f:
                f.write('add_working_directory "D:/w/1";\nmod "a.pack";\nmod "!!1212ad_mp_testtrigger.pack";\n'
                        'mod "!!1212ad_mp_tracer.pack";\n\nmod "b.pack"\n')
            with mock.patch.object(aibench, "GAME", tmp):
                self.assertEqual(aibench.pack_lines(), ['add_working_directory "D:/w/1";', 'mod "a.pack";', 'mod "b.pack";'])
            with mock.patch.object(aibench, "GAME", tmp):
                self.assertTrue(aibench.game_args('"s.save"').endswith('game_startup_mode campaign_load "s.save";'))


if __name__ == "__main__":
    unittest.main()
