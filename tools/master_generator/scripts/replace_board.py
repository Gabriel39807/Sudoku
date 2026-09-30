"""Regenerate ONE evil or mythic board with the same pipeline as the datasets.

Usage (from the repository root):
    python tools/master_generator/scripts/replace_board.py evil 912
    python tools/master_generator/scripts/replace_board.py mythic 442

The board keeps its id, tramo and level_index. The new puzzle is rejected if
its hash already exists in any difficulty folder of flutter_app/assets/boards.
"""
import json
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, ROOT)

from tools.master_generator.variants import evil_9x9, mythic_9x9  # noqa: E402

BOARDS_DIR = os.path.join(ROOT, "flutter_app", "assets", "boards")
DIFFICULTIES = ["easy", "intermediate", "hard", "expert", "evil", "mythic"]


def existing_puzzles() -> set:
    seen = set()
    for difficulty in DIFFICULTIES:
        folder = os.path.join(BOARDS_DIR, difficulty)
        for name in os.listdir(folder):
            if name.endswith(".json") and not name.startswith("."):
                with open(os.path.join(folder, name), encoding="utf-8") as handle:
                    seen.add(json.load(handle)["puzzle"])
    return seen


def tramo_for(tramos, idx):
    return next(t for t in tramos if t["start"] <= idx <= t["end"])


def build_evil(idx, gen):
    tramo = tramo_for(evil_9x9.TRAMO_CONFIG, idx)
    clues = evil_9x9._pick_clues_tramo5(idx) if tramo["clues"] == 0 else tramo["clues"]
    result = gen.generate_one(clues, tramo["tech_ids"], evil_9x9._pick_symmetry(idx), 30)
    effective = dict(tramo, clues=clues)
    return result and evil_9x9._make_board_entry(idx, result, effective)


def build_mythic(idx, gen):
    tramo = tramo_for(mythic_9x9._build_tramo_config(), idx)
    spec = tramo["clues"]
    clues = mythic_9x9._pick_clues_in_range(idx, spec[0], spec[1]) if isinstance(spec, tuple) else spec
    sym = mythic_9x9._pick_symmetry(idx)
    if sym in ("rotational", "mirror") and isinstance(spec, tuple) and spec[1] <= 26:
        clues = 27
    attempts = 60 if sym in ("rotational", "mirror") else 30
    result = gen.generate_one(clues, tramo["tech_ids"], sym, attempts)
    return result and mythic_9x9._make_board_entry(idx, result, tramo)


def main(difficulty, idx, tries=20):
    module, build = (evil_9x9, build_evil) if difficulty == "evil" else (mythic_9x9, build_mythic)
    gen = (module.Evil9x9Generator if difficulty == "evil" else module.Mythic9x9Generator)()
    taken = existing_puzzles()
    try:
        for _ in range(tries):
            entry = build(idx, gen)
            if entry and entry["puzzle"] not in taken:
                path = os.path.join(BOARDS_DIR, difficulty, f"{difficulty}_{idx:04d}.json")
                with open(path, "w", encoding="utf-8") as handle:
                    json.dump(entry, handle, indent=2)
                print(f"replaced {entry['id']}: {entry['clues']} clues, hash {entry['hash']}")
                return
    finally:
        module._restore_all()
    sys.exit(f"no unique {difficulty} puzzle generated in {tries} tries")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("evil", "mythic"):
        sys.exit(__doc__)
    main(sys.argv[1], int(sys.argv[2]))
