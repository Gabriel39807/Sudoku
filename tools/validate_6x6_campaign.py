"""Validate all 75 campaign 6x6 levels against rows, columns, and blocks.

Tests TWO block layouts:
  A. 2x3 (BOX_ROWS=2, BOX_COLS=3) -- Python generator layout
  B. 3x2 (subgridWidth=2, subgridHeight=3) -- Dart BoardConfig.mini6 layout
"""

import json
import os
import sys
from collections import defaultdict

STAGE_DIR = os.path.join(
    os.path.dirname(__file__), "..",
    "flutter_app", "assets", "boards", "campaign", "stage_02",
)

N = 6


def parse_board(s: str) -> list[list[int]]:
    assert len(s) == 36, f"Expected 36 chars, got {len(s)}"
    return [[int(s[r * N + c]) for c in range(N)] for r in range(N)]


def check_rows(grid: list[list[int]]) -> list[int]:
    bad = []
    for r in range(N):
        vals = [v for v in grid[r] if v != 0]
        if len(vals) != len(set(vals)):
            bad.append(r)
    return bad


def check_cols(grid: list[list[int]]) -> list[int]:
    bad = []
    for c in range(N):
        vals = [grid[r][c] for r in range(N) if grid[r][c] != 0]
        if len(vals) != len(set(vals)):
            bad.append(c)
    return bad


def check_blocks_2x3(grid: list[list[int]]) -> list[tuple[int, int]]:
    """2 rows x 3 columns per block (Python generator layout)."""
    rows_per, cols_per = 2, 3
    bad = []
    for br in range(0, N, rows_per):
        for bc in range(0, N, cols_per):
            vals = []
            for dr in range(rows_per):
                for dc in range(cols_per):
                    v = grid[br + dr][bc + dc]
                    if v != 0:
                        vals.append(v)
            if len(vals) != len(set(vals)):
                bad.append((br, bc))
    return bad


def check_blocks_3x2(grid: list[list[int]]) -> list[tuple[int, int]]:
    """3 rows x 2 columns per block (Dart BoardConfig.mini6 layout)."""
    rows_per, cols_per = 3, 2
    bad = []
    for br in range(0, N, rows_per):
        for bc in range(0, N, cols_per):
            vals = []
            for dr in range(rows_per):
                for dc in range(cols_per):
                    v = grid[br + dr][bc + dc]
                    if v != 0:
                        vals.append(v)
            if len(vals) != len(set(vals)):
                bad.append((br, bc))
    return bad


def print_board(grid: list[list[int]]) -> str:
    lines = []
    for r in range(N):
        line = " ".join(str(v) if v != 0 else "." for v in grid[r])
        lines.append(f"    {line}")
    return "\n".join(lines)


def main():
    if not os.path.isdir(STAGE_DIR):
        print(f"ERROR: Directory not found: {STAGE_DIR}")
        sys.exit(1)

    files = sorted(os.listdir(STAGE_DIR))
    json_files = [f for f in files if f.endswith(".json")]
    print(f"Found {len(json_files)} JSON files in {STAGE_DIR}")
    print()

    fail_puzzles = []
    fail_solutions_rows = []
    fail_solutions_cols = []
    fail_solutions_blocks_python = []   # 2x3
    fail_solutions_blocks_dart = []     # 3x2

    for fname in json_files:
        path = os.path.join(STAGE_DIR, fname)
        with open(path) as f:
            data = json.load(f)

        level_id = data.get("level_id", fname)
        puzzle_str = data.get("puzzle", "")
        solution_str = data.get("solution", "")

        puzzle = parse_board(puzzle_str)
        solution = parse_board(solution_str)

        # Check puzzles (for reference)
        bad_rows = check_rows(puzzle)
        bad_cols = check_cols(puzzle)
        bad_blocks_2x3 = check_blocks_2x3(puzzle)
        bad_blocks_3x2 = check_blocks_3x2(puzzle)
        if bad_rows or bad_cols or bad_blocks_2x3 or bad_blocks_3x2:
            fail_puzzles.append((level_id, bad_rows, bad_cols, bad_blocks_2x3, bad_blocks_3x2, puzzle))

        # Check SOLUTIONS (these MUST be valid)
        bad_rows = check_rows(solution)
        bad_cols = check_cols(solution)
        bad_blocks_2x3 = check_blocks_2x3(solution)
        bad_blocks_3x2 = check_blocks_3x2(solution)

        if bad_rows:
            fail_solutions_rows.append((level_id, bad_rows))
        if bad_cols:
            fail_solutions_cols.append((level_id, bad_cols))
        if bad_blocks_2x3:
            fail_solutions_blocks_python.append((level_id, bad_blocks_2x3))
        if bad_blocks_3x2:
            fail_solutions_blocks_dart.append((level_id, bad_blocks_3x2, solution))

    # ── Report ────────────────────────────────────────────────────────────────
    print("=" * 72)
    print("  VALIDATION REPORT: Campaign Stage 02 -- Mini 6x6 (75 levels)")
    print("=" * 72)

    # --- Puzzles ---
    print()
    print(f"PUZZLES with issues: {len(fail_puzzles)} / {len(json_files)}")
    if fail_puzzles:
        for lid, br, bc, b2x3, b3x2, board in fail_puzzles:
            print(f"  {lid}:")
            if br:
                print(f"      Rows with duplicates: {br}")
            if bc:
                print(f"      Cols with duplicates: {bc}")
            if b2x3:
                print(f"      Blocks 2x3 (Python): {b2x3}")
            if b3x2:
                print(f"      Blocks 3x2 (Dart):   {b3x2}")

    # --- Solutions: Rows ---
    print()
    print(f"SOLUTIONS - Rows with duplicates: {len(fail_solutions_rows)} / {len(json_files)}")
    if fail_solutions_rows:
        for lid, br in fail_solutions_rows:
            print(f"  FAIL {lid}: rows {br}")

    # --- Solutions: Columns ---
    print()
    print(f"SOLUTIONS - Cols with duplicates: {len(fail_solutions_cols)} / {len(json_files)}")
    if fail_solutions_cols:
        for lid, bc in fail_solutions_cols:
            print(f"  FAIL {lid}: cols {bc}")

    # --- Solutions: Blocks 2x3 (Python generator layout) ---
    print()
    print(f"SOLUTIONS - Blocks 2x3 (Python gen): {len(fail_solutions_blocks_python)} / {len(json_files)}")
    if fail_solutions_blocks_python:
        for lid, bb in fail_solutions_blocks_python:
            print(f"  FAIL {lid}: blocks starting at {bb}")
    else:
        print("  ALL PASS -- Generated blocks match 2x3 layout")

    # --- Solutions: Blocks 3x2 (Dart BoardConfig.mini6 layout) ---
    print()
    print(f"SOLUTIONS - Blocks 3x2 (Dart mini6): {len(fail_solutions_blocks_dart)} / {len(json_files)}")
    if fail_solutions_blocks_dart:
        print()
        print("  DETAILS (first 3):")
        for lid, bb, board in fail_solutions_blocks_dart[:3]:
            print(f"  FAIL {lid}: blocks starting at {bb}")
            print(print_board(board))
            print()

    # --- Final verdict ---
    print()
    print("-" * 72)
    print("  FINAL VERDICT")
    print("-" * 72)

    any_fail = (
        fail_solutions_rows
        or fail_solutions_cols
        or fail_solutions_blocks_python
        or fail_solutions_blocks_dart
    )

    if not any_fail:
        print()
        print("  ALL 75 LEVELS VALIDATE CORRECTLY against ALL layouts")
    else:
        if fail_solutions_rows or fail_solutions_cols:
            print()
            print("  CRITICAL: Solutions failing row/col constraints!")

        if fail_solutions_blocks_dart:
            print()
            print("  CRITICAL: Block layout mismatch!")
            print(f"  Solutions were generated with 2x3 blocks (Python)")
            print(f"  But Dart app validates with 3x2 blocks (BoardConfig.mini6)")
            print(f"  Affected: {len(fail_solutions_blocks_dart)} / {len(json_files)} levels")
            print()
            print("  Level IDs that fail under Dart 3x2 block validation:")
            for lid, _, _ in fail_solutions_blocks_dart:
                print(f"    {lid}")

        if fail_solutions_blocks_python:
            print()
            print(f"  UNEXPECTED: {len(fail_solutions_blocks_python)} levels fail 2x3 (generator's own layout)")


if __name__ == "__main__":
    main()
