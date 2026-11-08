#!/usr/bin/env python3
"""Attila 64-bit Effects Patch: one-click install and undo of the parallel effects update for the Attila 64-bit beta.

Double-click (or run without arguments) for the window. Command line, for tests and support:
  python tools/attila64_effects_patcher.py --status | --install | --undo [--game <attila64\\Attila>] [--script <user.script.txt>]

Install: finds Total War: ATTILA through Steam's library folders, checks that attila64\\Attila is the known game version,
writes the patches from attila64_patch.py (locks for the shared effects state) and adds "VFX_PARALLEL_UPDATER true;" to
the 64-bit game's user.script.txt. Undo writes the original bytes back and removes that line. Nothing else is changed.
Effects are visual only, so players with and without the patch can play together.
Built into an .exe with build_effects_patcher.py. Findings: notes/performance/benchmarks.md (BENCH-3).
"""
import argparse, os, re, subprocess, sys

import attila64_patch as ap

TITLE = "Attila 64-bit Effects Patch"
VERSION = "1.0"
LINE = "VFX_PARALLEL_UPDATER true;"
GAME_REL = os.path.join("steamapps", "common", "Total War Attila", "attila64", "Attila")
USER_SCRIPT = os.path.join(os.path.expanduser("~"), "attila64_home", ".Creative Assembly", "Attila", "scripts", "user.script.txt")


class PatchError(Exception):
    pass


def steam_roots():
    roots = []
    try:
        import winreg
        for hive, key, value in ((winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam", "SteamPath"),
                                 (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath"),
                                 (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\Valve\Steam", "InstallPath")):
            try:
                with winreg.OpenKey(hive, key) as k:
                    path = os.path.normpath(winreg.QueryValueEx(k, value)[0])
                if os.path.normcase(path) not in [os.path.normcase(r) for r in roots]:
                    roots.append(path)
            except OSError:
                pass
    except ImportError:
        pass
    return roots


def steam_libraries(root):
    libs = [root]
    vdf = os.path.join(root, "steamapps", "libraryfolders.vdf")
    if os.path.exists(vdf):
        with open(vdf, encoding="utf-8", errors="replace") as f:
            for m in re.finditer(r'"path"\s+"([^"]+)"', f.read()):
                path = os.path.normpath(m.group(1).replace("\\\\", "\\"))
                if os.path.normcase(path) not in [os.path.normcase(p) for p in libs]:
                    libs.append(path)
    return libs


def find_game(roots=None):
    for root in roots if roots is not None else steam_roots():
        for lib in steam_libraries(root):
            game = os.path.join(lib, GAME_REL)
            if os.path.isfile(game):
                return game
    return None


def game_running():
    flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
    out = subprocess.run(["tasklist", "/fi", "imagename eq attila64.exe", "/fo", "csv", "/nh"],
                         capture_output=True, text=True, creationflags=flags).stdout
    return "attila64.exe" in out.lower()


def has_line(script):
    if not os.path.exists(script):
        return False
    with open(script, encoding="utf-8", errors="replace") as f:
        return any(l.strip() == LINE for l in f.read().splitlines())


def add_line(script):
    if has_line(script):
        return
    os.makedirs(os.path.dirname(script), exist_ok=True)
    text = ""
    if os.path.exists(script):
        with open(script, encoding="utf-8", errors="replace", newline="") as f:
            text = f.read()
    sep = "" if not text or text.endswith(("\n", "\r")) else "\r\n"
    with open(script, "w", encoding="utf-8", newline="") as f:
        f.write(text + sep + LINE + "\r\n")


def remove_line(script):
    if not os.path.exists(script):
        return
    with open(script, encoding="utf-8", errors="replace", newline="") as f:
        text = f.read()
    kept = re.sub(r"(?:\r\n|\n|\r)?[ \t]*" + re.escape(LINE) + r"[ \t]*(?=\r\n|\n|\r|$)(?:\r\n|\n|\r)?",
                  lambda m: "\r\n" if m.group(0).startswith(("\r", "\n")) and m.group(0).endswith(("\n", "\r")) and m.start() > 0 and m.end() < len(text) else "",
                  text)
    if kept.strip():
        with open(script, "w", encoding="utf-8", newline="") as f:
            f.write(kept)
    else:
        os.remove(script)


def game_state(game):
    states = {s for n, s in ap.status(game).items() if n in ap.SHIPPED}
    return states.pop() if len(states) == 1 else "unknown"


def status(game, script):
    return game_state(game), has_line(script)


def _check(game):
    if not game or not os.path.isfile(game):
        raise PatchError("The Attila 64-bit game file was not found. Install Attila 64-bit first, or choose its folder.")
    if game_running():
        raise PatchError("Attila 64-bit is running. Close the game and try again.")
    if game_state(game) == "unknown":
        raise PatchError("This Attila 64-bit game file is a version this patch doesn't know (Steam or the 64-bit installer "
                         "may have updated it). Nothing was changed. A new patch version is needed.")


def install(game, script):
    _check(game)
    try:
        ap.apply(game, ap.SHIPPED)
    except SystemExit as e:
        raise PatchError(str(e))
    except PermissionError:
        raise PatchError("Windows refused to write the game file. Close the game, or run this as administrator.")
    add_line(script)


def undo(game, script):
    _check(game)
    try:
        ap.revert(game, ap.SHIPPED)
    except SystemExit as e:
        raise PatchError(str(e))
    except PermissionError:
        raise PatchError("Windows refused to write the game file. Close the game, or run this as administrator.")
    remove_line(script)


def describe(game, script):
    if not game:
        return "Attila 64-bit not found. Use \"Choose folder\" to pick your Total War Attila folder."
    state, line = status(game, script)
    where = os.path.dirname(os.path.dirname(game))
    if state == "patched" and line:
        s = "INSTALLED: effects update on all CPU cores."
    elif state == "original" and not line:
        s = "Not installed."
    elif state == "unknown":
        s = "Unknown game version: this patch can't be used on it."
    else:
        s = "Partly installed (" + ("game file patched" if state == "patched" else "game file not patched") + ", " + \
            ("startup line present" if line else "startup line missing") + "). Press Install or Undo to finish."
    return f"Game: {where}\n\n{s}"


def gui():
    import tkinter as tk
    from tkinter import filedialog, messagebox
    state = {"game": find_game()}
    root = tk.Tk()
    root.title(f"{TITLE} {VERSION}")
    root.resizable(False, False)
    tk.Label(root, text=TITLE, font=("Segoe UI", 14, "bold")).pack(padx=16, pady=(14, 2))
    tk.Label(root, text="Runs the battle effects update on all CPU cores instead of one.\n"
                        "Visual only: you can still play with people who don't have it.",
             font=("Segoe UI", 9), justify="center").pack(padx=16)
    info = tk.Label(root, text="", font=("Segoe UI", 10), justify="left", wraplength=460, anchor="w")
    info.pack(padx=16, pady=12, fill="x")

    def refresh():
        info.config(text=describe(state["game"], USER_SCRIPT))

    def run(action, done):
        try:
            action(state["game"], USER_SCRIPT)
            messagebox.showinfo(TITLE, done)
        except PatchError as e:
            messagebox.showerror(TITLE, str(e))
        refresh()

    def choose():
        folder = filedialog.askdirectory(title="Choose your Total War Attila folder")
        if folder:
            game = os.path.join(folder, "attila64", "Attila")
            if os.path.isfile(game):
                state["game"] = game
            else:
                messagebox.showerror(TITLE, "No attila64\\Attila in that folder. Pick the Total War Attila folder that has the attila64 folder.")
        refresh()

    row = tk.Frame(root)
    row.pack(padx=16, pady=(0, 14))
    tk.Button(row, text="Install", width=12, command=lambda: run(install, "Installed. Start the game from the \"Attila 64-bit\" icon as usual.")).pack(side="left", padx=4)
    tk.Button(row, text="Undo", width=12, command=lambda: run(undo, "Removed. The game is back to how it was.")).pack(side="left", padx=4)
    tk.Button(row, text="Choose folder", width=12, command=choose).pack(side="left", padx=4)
    tk.Button(row, text="Close", width=12, command=root.destroy).pack(side="left", padx=4)
    refresh()
    root.mainloop()


def main(argv=None):
    p = argparse.ArgumentParser(description=TITLE)
    g = p.add_mutually_exclusive_group()
    g.add_argument("--status", action="store_true")
    g.add_argument("--install", action="store_true")
    g.add_argument("--undo", action="store_true")
    p.add_argument("--game", help="path to attila64\\Attila (default: found through Steam)")
    p.add_argument("--script", default=USER_SCRIPT, help="the 64-bit game's user.script.txt")
    a = p.parse_args(argv)
    if not (a.status or a.install or a.undo):
        gui()
        return 0
    game = a.game or find_game()
    try:
        if a.install:
            install(game, a.script)
        elif a.undo:
            undo(game, a.script)
    except PatchError as e:
        print(f"error: {e}")
        return 1
    print(describe(game, a.script))
    return 0


if __name__ == "__main__":
    sys.exit(main())
