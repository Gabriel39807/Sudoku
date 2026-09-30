"""Verify frame assets and pubspec.yaml configuration.

Usage:
    python tools/generate_frame_catalog.py

Scans:
    flutter_app/assets/cosmetics/board_frames/
    flutter_app/assets/cosmetics/premium_frames/

Validates:
    - All frame folders contain the required frame file (frame.webp or frame.mp4)
    - pubspec.yaml declares the parent asset directories
    - Detects preview/thumbnail files

Reports:
    Board frames found, premium frames found, types, previews, warnings.

The FrameCatalog itself is built at RUNTIME from AssetManifest.json,
so no code generation is needed.
"""

import sys
from pathlib import Path

FLUTTER_APP = Path(__file__).resolve().parent.parent / "flutter_app"
PREMIUM_DIR = FLUTTER_APP / "assets" / "cosmetics" / "premium_frames"
BOARD_FRAMES_DIR = FLUTTER_APP / "assets" / "cosmetics" / "board_frames"
PUBSPEC_FILE = FLUTTER_APP / "pubspec.yaml"

REQUIRED_BOARD_DIRS = [
    "assets/cosmetics/board_frames/",
]
REQUIRED_PREMIUM_DIRS = [
    "assets/cosmetics/premium_frames/",
]


def friendly_name(folder: str) -> str:
    return folder.replace("_", " ").replace("-", " ").title()


def detect_board_frames() -> list[dict]:
    frames = []
    if not BOARD_FRAMES_DIR.is_dir():
        print(f"[WARN] board_frames dir not found: {BOARD_FRAMES_DIR}")
        return frames

    for rarity_dir in sorted(BOARD_FRAMES_DIR.iterdir()):
        if not rarity_dir.is_dir():
            continue
        rarity = rarity_dir.name

        for frame_dir in sorted(rarity_dir.iterdir()):
            if not frame_dir.is_dir():
                continue
            frame_id = frame_dir.name
            frame_webp = frame_dir / "frame.webp"
            if not frame_webp.is_file():
                print(f"  [WARN] {rarity}/{frame_id}: missing frame.webp")
                continue

            preview = None
            for pf in ("preview.webp", "preview.png", "thumbnail.webp", "thumbnail.png"):
                if (frame_dir / pf).is_file():
                    preview = pf
                    break

            frames.append({
                "id": frame_id,
                "name": friendly_name(frame_id),
                "folder": frame_dir,
                "rarity": rarity,
                "frame_file": "frame.webp",
                "type_label": "staticImage",
                "preview": preview,
            })

    return frames


def detect_premium_frames() -> list[dict]:
    frames = []
    if not PREMIUM_DIR.is_dir():
        print(f"[WARN] premium_frames dir not found: {PREMIUM_DIR}")
        return frames

    for entry in sorted(PREMIUM_DIR.iterdir()):
        if not entry.is_dir():
            continue

        folder = entry.name
        assets = {f.name for f in entry.iterdir() if f.is_file()}

        has_mp4 = "frame.mp4" in assets
        has_webp = "frame.webp" in assets

        if not has_mp4 and not has_webp:
            print(f"  [WARN] {folder}: no frame.mp4 or frame.webp found — SKIPPED")
            continue

        frame_file = "frame.mp4" if has_mp4 else "frame.webp"
        type_label = "premiumVideo" if has_mp4 else "staticImage"

        preview = None
        for pf in ("preview.webp", "preview.png", "thumbnail.webp", "thumbnail.png"):
            if pf in assets:
                preview = pf
                break

        frames.append({
            "id": folder,
            "name": friendly_name(folder),
            "folder": folder,
            "frame_file": frame_file,
            "type_label": type_label,
            "preview": preview,
        })

    return frames


def verify_pubspec() -> list[str]:
    if not PUBSPEC_FILE.is_file():
        return []

    pubspec = PUBSPEC_FILE.read_text(encoding="utf-8")
    missing = []
    for required_dir in REQUIRED_BOARD_DIRS + REQUIRED_PREMIUM_DIRS:
        asset_line = f"    - {required_dir}"
        if asset_line not in pubspec:
            missing.append(required_dir)
    return missing


def print_report(board_frames: list[dict], premium_frames: list[dict], missing: list[str]):
    print("=" * 72)
    print("  FRAME ASSET VERIFIER")
    print("=" * 72)

    print(f"\n  Board frames found: {len(board_frames)}")
    for f in board_frames:
        preview_info = f" preview={f['preview'] or 'NONE'}"
        print(f"    [{f['rarity']:>10}] {f['id']:30s} -> {f['name']}  ({preview_info})")

    print(f"\n  Premium frames found: {len(premium_frames)}")
    for f in premium_frames:
        preview_info = f"  preview={f['preview'] or 'NONE'}"
        print(f"    [{f['type_label']:>13}] {f['id']:30s} -> {f['name']}  ({preview_info})")

    print()
    if missing:
        print(f"  MISSING from pubspec.yaml ({len(missing)}):")
        for d in missing:
            print(f"    - {d}")
    else:
        print(f"  pubspec.yaml: ALL parent directories declared")

    print()
    total = len(board_frames) + len(premium_frames)
    print(f"  Total frames discovered: {total}")
    print()
    print("  FrameCatalog loads dynamically at RUNTIME via AssetManifest.")
    print("  No code generation needed. Just add assets/folders and re-run")
    print("  `flutter pub get` to bundle the new assets.")


def main():
    board_frames = detect_board_frames()
    premium_frames = detect_premium_frames()
    missing = verify_pubspec()
    print_report(board_frames, premium_frames, missing)
    return 0


if __name__ == "__main__":
    sys.exit(main())
