"""Read-only dead code report for the Flutter app (standard library only).

Usage (from the repository root):
    python tools/dead_code_report.py

Reports:
  1. Files under flutter_app/lib that no other file imports (except main.dart).
  2. Top-level classes, enums, mixins, typedefs, constants and functions whose
     name appears only once in lib/ and test/ (their own declaration).

Heuristic: a name is matched as a whole word, so a symbol can look "used" when an
unrelated identifier shares its name. Every candidate must still be checked by hand
(dynamic asset paths, JSON keys and reflection are not visible here).
"""
import collections
import os
import re

APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "flutter_app")
IMPORT = re.compile(r"""(?:import|export|part)\s+['"]([^'"]+)['"]""")
DECLARATION = re.compile(
    r"^(?:abstract\s+|final\s+|sealed\s+|base\s+)*(?:class|enum|mixin|typedef)\s+([A-Za-z]\w*)"
    r"|^(?:final|const)\s+(?:[\w<>?, ]+\s+)?([a-z]\w*)\s*="
    r"|^(?:Future<[^>]*>|Future|void|bool|int|double|String|[A-Z]\w*(?:<[^>]*>)?)\s+([a-z]\w*)\s*\(",
    re.M,
)


def dart_files(folder):
    for base, _, names in os.walk(os.path.join(APP, folder)):
        for name in names:
            if name.endswith(".dart"):
                yield os.path.normpath(os.path.join(base, name))


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def imported_targets(path, text):
    """Absolute paths of the project files imported by `path`."""
    targets = set()
    for spec in IMPORT.findall(text):
        if spec.startswith("package:flutter_app/"):
            targets.add(os.path.normpath(os.path.join(APP, "lib", spec[len("package:flutter_app/"):])))
        elif not spec.startswith(("package:", "dart:")):
            targets.add(os.path.normpath(os.path.join(os.path.dirname(path), spec)))
    return targets


def main():
    lib = {path: read(path) for path in dart_files("lib")}
    tests = {path: read(path) for path in dart_files("test")}

    imported = set()
    for path, text in {**lib, **tests}.items():
        imported |= imported_targets(path, text)
    print("== Files in lib/ that nothing imports")
    orphans = [p for p in sorted(lib) if p not in imported and os.path.basename(p) != "main.dart"]
    for path in orphans:
        print("  " + os.path.relpath(path, APP).replace(os.sep, "/"))
    print(f"  ({len(orphans)} files)")

    words = collections.Counter(re.findall(r"\b[A-Za-z_]\w*\b", "\n".join({**lib, **tests}.values())))
    print("== Top-level symbols referenced only by their own declaration")
    unused = []
    for path, text in sorted(lib.items()):
        for match in DECLARATION.finditer(text):
            name = next(group for group in match.groups() if group)
            if name != "main" and words[name] <= 1:
                unused.append((os.path.relpath(path, APP).replace(os.sep, "/"), name))
    for path, name in unused:
        print(f"  {path}: {name}")
    print(f"  ({len(unused)} symbols)")


if __name__ == "__main__":
    main()
