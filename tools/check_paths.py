"""Report broken res:// paths and unknown uid:// references in the Godot project.

Usage (from the repo root):  python tools/check_paths.py
Exit code is 1 if anything is broken, so it can be used in scripts/CI.

- ERROR: a uid:// that no file declares, or a res:// path that doesn't exist
  with no valid uid to fall back on. These will break at runtime.
- STALE: an ext_resource whose path is missing but whose uid is valid. Godot
  recovers via the uid (with a warning); re-saving the file in the editor fixes it.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "godot-source"
SCAN_EXTS = {".tscn", ".tres", ".gd", ".godot", ".cfg"}
SKIP_DIRS = {".godot", "addons"}

UID_DECL = re.compile(r'^\[gd_(?:scene|resource)[^\]]*\buid="(uid://\w+)"')
UID_REF = re.compile(r"uid://\w+")
# Quoted paths may contain spaces; unquoted ones end at whitespace/brackets.
RES_REF = re.compile(r'"(res://[^"]+)"|(res://[^\s"\')\]]+)')
EXT_RES = re.compile(r'\[ext_resource[^\]]*\]')


def project_files() -> list[Path]:
    return [
        p for p in ROOT.rglob("*")
        if p.is_file() and not any(part in SKIP_DIRS for part in p.relative_to(ROOT).parts)
    ]


def known_uids(files: list[Path]) -> set[str]:
    uids: set[str] = set()
    for p in files:
        if p.suffix in {".tscn", ".tres"}:
            with p.open(encoding="utf-8", errors="replace") as f:
                m = UID_DECL.match(f.readline())
            if m:
                uids.add(m.group(1))
        elif p.suffix in {".uid", ".import"}:  # scripts' .gd.uid, imported assets' .import
            m = UID_REF.search(p.read_text(encoding="utf-8", errors="replace"))
            if m:
                uids.add(m.group(0))
    return uids


def res_path_of(m: re.Match[str]) -> str:
    return m.group(1) or m.group(2)


def res_exists(res_path: str) -> bool:
    return (ROOT / res_path.removeprefix("res://").split("::")[0]).exists()


def main() -> int:
    files = project_files()
    uids = known_uids(files)
    errors: list[str] = []
    stale: list[str] = []

    for p in files:
        if p.suffix not in SCAN_EXTS:
            continue
        rel = p.relative_to(ROOT).as_posix()
        for n, line in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if line.startswith("[gd_"):
                continue  # the file's own uid declaration
            where = f"{rel}:{n}"
            if EXT_RES.search(line):
                uid = UID_REF.search(line)
                path = RES_REF.search(line)
                path_ok = path is None or res_exists(res_path_of(path))
                uid_ok = uid is None or uid.group(0) in uids
                if path_ok and uid_ok:
                    continue
                if uid is not None and uid_ok:
                    stale.append(f"{where}  {res_path_of(path) if path else ''}")
                else:
                    errors.append(f"{where}  {line.strip()}")
                continue
            for m in UID_REF.finditer(line):
                if m.group(0) not in uids:
                    errors.append(f"{where}  unknown {m.group(0)}")
            for m in RES_REF.finditer(line):
                if not res_exists(res_path_of(m)):
                    errors.append(f"{where}  missing {res_path_of(m)}")

    for label, items in (("ERROR", errors), ("STALE", stale)):
        for item in items:
            print(f"{label}  {item}")
    print(f"\n{len(errors)} broken, {len(stale)} stale (recoverable) references.")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
