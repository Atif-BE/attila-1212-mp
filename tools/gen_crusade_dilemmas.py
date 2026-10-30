"""Generate the MP crusade join dilemmas (PUI-1, blocker 1): one dilemma per crusade, 5 to 9.

One per crusade, so "Not this Crusade." (the MP_Choice "never" snooze) does not carry over to the next one.

Output: src/db/*/mpfix_crusade_*.tsv and src/text/db/mpfix_crusade_dilemmas.loc.tsv

Usage: python tools/gen_crusade_dilemmas.py
The output is deterministic (fixed GUIDs and ids), so re-running it changes nothing.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PREFIX = "mpfix_crusade_join_"
CHOICES = ("FIRST", "SECOND", "THIRD", "FOURTH")
JUNCTION_ID_START = 7716000
PAYLOAD_ID_START = 7717000

GUIDS = {
    "dilemmas": "6b1f3a9c-7d2e-4f8b-8c4a-2e3d4f5a6b01",
    "choice_details": "6b1f3a9c-7d2e-4f8b-8c4a-2e3d4f5a6b02",
    "option_junctions": "6b1f3a9c-7d2e-4f8b-8c4a-2e3d4f5a6b03",
    "payloads": "6b1f3a9c-7d2e-4f8b-8c4a-2e3d4f5a6b04",
}

# 1212's own crusade names (message_event_text_text_mk_event_crusade_<n>_title).
CRUSADES = ((5, "The Fifth Crusade"), (6, "The Sixth Crusade"), (7, "The Seventh Crusade"),
            (8, "The Eighth Crusade"), (9, "The Ninth Crusade"))
DESCRIPTION = (
    "The Pope has called on all Christendom to take up the cross. Joining the Crusade means war with its target, "
    "and earns the Pope's favour, lifting any excommunication. Only the army led by our faction leader marches "
    "under the Crusade's banner."
    "\\n\\nIf we wait, we can be asked again next turn or in 5 turns."
    "\\n\\nIf we refuse, we will not be asked again during this Crusade."
)
LABELS = ("Join the Crusade!", "Not yet.", "Not for 5 turns.", "Not this Crusade.")
TITLES = (
    "You join the Crusade!",
    "We will be asked again at the start of our next turn.",
    "We will be asked again in 5 turns.",
    "We will not be asked again during this Crusade.",
)


def write(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def generate(root=ROOT):
    db = os.path.join(root, "src", "db")
    dilemmas = ["#guid\t" + GUIDS["dilemmas"], "#version\t3",
                "generate\tkey\tlocalised_description\tlocalised_title\tui_icon\tui_image\tprioritized\tevent_category"]
    choices = ["#guid\t" + GUIDS["choice_details"], "#version\t0", "choice_key\tdilemma_key"]
    junctions = ["#guid\t" + GUIDS["option_junctions"], "#version\t2", "dilemma_key\tid\toption_key\tvalue"]
    payloads = ["#guid\t" + GUIDS["payloads"], "#version\t2", "choice_key\tdilemma_key\tid\tpayload_key\tvalue"]
    loc = ["key\ttext\ttooltip"]
    junction_id, payload_id = JUNCTION_ID_START, PAYLOAD_ID_START
    for number, title in CRUSADES:
        key = PREFIX + str(number)
        dilemmas.append("\t".join(("false", key, DESCRIPTION, title, "rom_event_document.png", "mk_eur_faction_generic", "true", "Ybor")))
        for option, value in (("CND_CAMPAIGN", "main_attila"), ("VAR_CHANCE", "100"), ("GEN_TARGET_NONE", "\\N")):
            junctions.append("\t".join((key, str(junction_id), option, value)))
            junction_id += 1
        loc.append("dilemmas_localised_title_%s\t%s\ttrue" % (key, title))
        loc.append("dilemmas_localised_description_%s\t%s\ttrue" % (key, DESCRIPTION))
        for i, choice in enumerate(CHOICES):
            choices.append(choice + "\t" + key)
            payloads.append("\t".join((choice, key, str(payload_id), "att_payload_resolution_dummy", "DURATION[1];GLOBAL")))
            payload_id += 1
            loc.append("cdir_events_dilemma_choice_details_localised_choice_label_%s%s\t%s\ttrue" % (key, choice, LABELS[i]))
            loc.append("cdir_events_dilemma_choice_details_localised_choice_title_%s%s\t%s\ttrue" % (key, choice, TITLES[i]))

    write(os.path.join(db, "dilemmas_tables", "mpfix_crusade_dilemmas.tsv"), dilemmas)
    write(os.path.join(db, "cdir_events_dilemma_choice_details_tables", "mpfix_crusade_dilemma_choice_details.tsv"), choices)
    write(os.path.join(db, "cdir_events_dilemma_option_junctions_tables", "mpfix_crusade_dilemma_option_junctions.tsv"), junctions)
    write(os.path.join(db, "cdir_events_dilemma_payloads_tables", "mpfix_crusade_dilemma_payloads.tsv"), payloads)
    write(os.path.join(root, "src", "text", "db", "mpfix_crusade_dilemmas.loc.tsv"), loc)


if __name__ == "__main__":
    generate()
    print("generated %d crusade join dilemmas" % len(CRUSADES))
