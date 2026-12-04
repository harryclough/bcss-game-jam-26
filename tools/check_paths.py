"""Report broken file references in the Godot project.

Usage (from the repo root):  python tools/check_paths.py
Exit code is 1 if anything is broken, so it can be used in scripts/CI.

- ERROR: a uid:// that no file declares, or a res:// path that doesn't exist
  with no valid uid to fall back on. These will break at runtime.
- STALE: an ext_resource whose path is missing but whose uid is valid. Godot
  recovers via the uid (with a warning); re-saving the file in the editor fixes it.
- EMBEDDED: compared with the last commit, a scene/resource lost an external
  reference AND gained an embedded sub_resource of the same type. This is the
  "resource became unique to the scene" failure after a bad move/rename.
- REMOVED: an external reference disappeared since the last commit with nothing
  embedded in its place. Fine if you removed it on purpose.

Files are matched to their committed version by their own uid, so moves and
renames are compared correctly even before they're staged.
"""

import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "godot-source"
SCAN_EXTS = {".tscn", ".tres", ".gd", ".godot", ".cfg"}
SKIP_DIRS = {".godot", "addons"}

UID_DECL = re.compile(r'^\[gd_(?:scene|resource)[^\]]*\buid="(uid://\w+)"')
UID_REF = re.compile(r"uid://\w+")
# Quoted paths may contain spaces; unquoted ones end at whitespace/brackets.
RES_REF = re.compile(r'"(res://[^"]+)"|(res://[^\s"\')\]]+)')
EXT_RES = re.compile(r'\[ext_resource[^\]]*\]')
ATTR_TYPE = re.compile(r'\btype="([^"]+)"')
SUB_RES = re.compile(r'^\[sub_resource type="([^"]+)"', re.MULTILINE)


def read_text(p: Path) -> str:
    """Read a file, returning "" if it vanished mid-scan (e.g. the editor is moving files)."""
    try:
        return p.read_text(encoding="utf-8", errors="replace")
    except FileNotFoundError:
        return ""


def project_files() -> list[Path]:
    return [
        p for p in ROOT.rglob("*")
        if p.is_file() and not any(part in SKIP_DIRS for part in p.relative_to(ROOT).parts)
    ]


def known_uids(files: list[Path]) -> set[str]:
    uids: set[str] = set()
    for p in files:
        if p.suffix in {".tscn", ".tres"}:
            m = UID_DECL.match(read_text(p))
            if m:
                uids.add(m.group(1))
        elif p.suffix in {".uid", ".import"}:  # scripts' .gd.uid, imported assets' .import
            m = UID_REF.search(read_text(p))
            if m:
                uids.add(m.group(0))
    return uids


def res_path_of(m: re.Match[str]) -> str:
    return m.group(1) or m.group(2)


def res_exists(res_path: str) -> bool:
    return (ROOT / res_path.removeprefix("res://").split("::")[0]).exists()


def check_references(files: list[Path], uids: set[str]) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    stale: list[str] = []
    for p in files:
        if p.suffix not in SCAN_EXTS:
            continue
        rel = p.relative_to(ROOT).as_posix()
        for n, line in enumerate(read_text(p).splitlines(), 1):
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
    return errors, stale


# --- Comparison with the last commit -------------------------------------------

def committed_resources() -> dict[str, tuple[str, str]] | None:
    """Map uid -> (path, text) for every .tscn/.tres in HEAD, or None if git isn't usable."""
    def git(*args: str, stdin: bytes | None = None) -> bytes:
        return subprocess.run(["git", *args], cwd=ROOT, input=stdin,
                              capture_output=True, check=True).stdout
    try:
        names = git("ls-tree", "-r", "--name-only", "HEAD", ".").decode().splitlines()
    except (OSError, subprocess.CalledProcessError):
        return None
    names = [n for n in names if n.endswith((".tscn", ".tres"))]
    # One `git cat-file --batch` call instead of a process per file.
    out = git("cat-file", "--batch", stdin="".join(f"HEAD:./{n}\n" for n in names).encode())
    result: dict[str, tuple[str, str]] = {}
    pos = 0
    for name in names:
        header_end = out.index(b"\n", pos)
        size = int(out[pos:header_end].split()[2])
        text = out[header_end + 1: header_end + 1 + size].decode("utf-8", errors="replace")
        pos = header_end + 1 + size + 1
        m = UID_DECL.match(text)
        if m:
            result[m.group(1)] = (name, text)
    return result


def external_refs(text: str) -> dict[str, tuple[str, str]]:
    """Map each ext_resource (keyed by uid, else path) to (type, path)."""
    refs: dict[str, tuple[str, str]] = {}
    for m in EXT_RES.finditer(text):
        tag = m.group(0)
        uid = UID_REF.search(tag)
        path = RES_REF.search(tag)
        shown = res_path_of(path) if path else tag
        key = uid.group(0) if uid else shown
        t = ATTR_TYPE.search(tag)
        refs[key] = (t.group(1) if t else "?", shown)
    return refs


def check_against_head(files: list[Path]) -> tuple[list[str], list[str]] | None:
    head = committed_resources()
    if head is None:
        return None
    embedded: list[str] = []
    removed: list[str] = []
    for p in files:
        if p.suffix not in {".tscn", ".tres"}:
            continue
        text = read_text(p)
        m = UID_DECL.match(text)
        if not m or m.group(1) not in head:
            continue  # new file, nothing to compare against
        old_path, old_text = head[m.group(1)]
        if old_text == text:
            continue
        rel = p.relative_to(ROOT).as_posix()
        label = rel if rel == old_path else f"{rel} (was {old_path})"
        old_refs, new_refs = external_refs(old_text), external_refs(text)
        new_subs = Counter(SUB_RES.findall(text)) - Counter(SUB_RES.findall(old_text))
        for key, (rtype, old_target) in old_refs.items():
            if key in new_refs:
                continue
            line = f"{label}  {rtype} {old_target}"
            if new_subs[rtype] > 0:
                new_subs[rtype] -= 1
                embedded.append(line)
            else:
                removed.append(line)
    return embedded, removed


def main() -> int:
    files = project_files()
    errors, stale = check_references(files, known_uids(files))
    diff = check_against_head(files)
    embedded, removed = diff if diff else ([], [])

    for label, items in (("ERROR", errors), ("STALE", stale),
                         ("EMBEDDED", embedded), ("REMOVED", removed)):
        for item in items:
            print(f"{label:8}  {item}")
    print(f"\n{len(errors)} broken, {len(stale)} stale (recoverable) references.")
    if diff is None:
        print("Skipped comparison with last commit (git unavailable).")
    else:
        print(f"Since last commit: {len(embedded)} references became embedded, "
              f"{len(removed)} removed.")
    return 1 if errors or embedded else 0


if __name__ == "__main__":
    sys.exit(main())
