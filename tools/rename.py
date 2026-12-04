"""Rename/move/delete project files outside the Godot editor, keeping references intact.

Usage (from the repo root):
    python tools/rename.py [list]          dry run: validate and show what would happen
    python tools/rename.py [list] --apply  do it (the Godot editor must be closed)

The list (default tools/renames.txt) has one entry per line, paths relative to godot-source/:
    old/path.tscn -> new/path.tscn
    DELETE some/file.png
Text after " #" is a comment.

For each entry this:
  - moves/removes the file with git (so history follows it), along with its companion
    files (.uid for scripts, .import for imported assets);
  - rewrites every "res://old" path in the project's text files to "res://new".
UIDs don't change, so uid:// references need no rewriting.

Afterwards: run tools/check_paths.py, then open the project (or run Godot with --import)
so it rescans and reimports the moved assets.
"""

import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
ROOT = REPO / "godot-source"
COMPANIONS = (".uid", ".import")
TEXT_EXTS = {".tscn", ".tres", ".gd", ".godot", ".cfg", ".import"}
SKIP_DIRS = {".godot", "addons"}


def parse(list_path: Path) -> tuple[list[tuple[Path, Path]], list[Path]]:
    renames: list[tuple[Path, Path]] = []
    deletes: list[Path] = []
    for n, raw in enumerate(list_path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.split(" #", 1)[0].strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("DELETE "):
            deletes.append((ROOT / line[len("DELETE "):].strip()).resolve())
        elif "->" in line:
            old, new = (s.strip() for s in line.split("->", 1))
            renames.append(((ROOT / old).resolve(), (ROOT / new).resolve()))
        else:
            sys.exit(f"{list_path.name}:{n}: can't parse: {raw}")
    return renames, deletes


def validate(renames: list[tuple[Path, Path]], deletes: list[Path]) -> list[str]:
    problems: list[str] = []
    olds = {o for o, _ in renames}
    seen: set[str] = set()
    for old, new in renames:
        if not old.exists():
            problems.append(f"missing: {old.relative_to(REPO)}")
        case_only = str(old).lower() == str(new).lower()
        if new.exists() and new not in olds and not case_only:
            problems.append(f"target exists: {new.relative_to(REPO)}")
        key = str(new).lower()
        if key in seen:
            problems.append(f"two files renamed to: {new.relative_to(REPO)}")
        seen.add(key)
    for d in deletes:
        if not d.exists():
            problems.append(f"missing (delete): {d.relative_to(REPO)}")
    return problems


def res_path(p: Path) -> str | None:
    """res:// path for a file inside the Godot project, else None."""
    try:
        return "res://" + p.relative_to(ROOT).as_posix()
    except ValueError:
        return None


def with_companions(p: Path) -> list[Path]:
    return [p] + [p.with_name(p.name + ext) for ext in COMPANIONS if p.with_name(p.name + ext).exists()]


def godot_running() -> bool:
    try:
        out = subprocess.run(["tasklist"], capture_output=True, text=True).stdout
    except OSError:
        return False
    return "godot" in out.lower()


def git(*args: str) -> None:
    subprocess.run(["git", *args], cwd=REPO, check=True, capture_output=True)


def tracked(p: Path) -> bool:
    r = subprocess.run(["git", "ls-files", "--error-unmatch", str(p)], cwd=REPO, capture_output=True)
    return r.returncode == 0


def move(src: Path, dst: Path) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if not tracked(src):
        src.rename(dst)
        return
    if str(src).lower() == str(dst).lower():  # case-only rename: go via a temp name for Windows
        tmp = src.with_name(src.name + ".renaming")
        git("mv", str(src), str(tmp))
        src = tmp
    git("mv", str(src), str(dst))


def rewrite_paths(mapping: dict[str, str]) -> list[Path]:
    """Replace quoted res:// paths (whole path, or before ::subresource) in all project text files."""
    changed: list[Path] = []
    for p in ROOT.rglob("*"):
        if p.suffix not in TEXT_EXTS or not p.is_file():
            continue
        if any(part in SKIP_DIRS for part in p.relative_to(ROOT).parts):
            continue
        text = original = p.read_text(encoding="utf-8")
        for old, new in mapping.items():
            text = text.replace(f'"{old}"', f'"{new}"').replace(f'"{old}::', f'"{new}::')
        if text != original:
            p.write_text(text, encoding="utf-8", newline="")
            changed.append(p)
    return changed


def remove_empty_dirs(dirs: set[Path]) -> None:
    for d in sorted(dirs, key=lambda d: len(d.parts), reverse=True):
        while d not in (ROOT, REPO) and d.exists() and not any(d.iterdir()):
            d.rmdir()
            d = d.parent


def main() -> int:
    args = [a for a in sys.argv[1:] if a != "--apply"]
    apply = "--apply" in sys.argv
    list_path = Path(args[0]) if args else REPO / "tools" / "renames.txt"
    renames, deletes = parse(list_path)

    problems = validate(renames, deletes)
    for p in problems:
        print("PROBLEM ", p)
    if problems:
        return 1

    # Every file that moves, including companions, mapped to its new location.
    moves: list[tuple[Path, Path]] = []
    for old, new in renames:
        for f in with_companions(old):
            moves.append((f, new.with_name(new.name + f.name[len(old.name):])))
    removals = [f for d in deletes for f in with_companions(d)]
    mapping = {res_path(o): res_path(n) for o, n in renames if res_path(o) and res_path(n)}

    print(f"{len(renames)} renames ({len(moves)} files with companions), "
          f"{len(deletes)} deletes ({len(removals)} files), {len(mapping)} res:// paths to rewrite.")
    for d in deletes:
        if res_path(d):
            print(f"  note: references to {res_path(d)} are not rewritten; run check_paths.py afterwards")

    if not apply:
        print("Dry run only. Re-run with --apply to make the changes.")
        return 0
    if godot_running():
        print("A Godot process is running. Close the editor first.")
        return 1

    old_dirs = {o.parent for o, _ in moves} | {r.parent for r in removals}
    for src, dst in moves:
        move(src, dst)
    for f in removals:
        if tracked(f):
            git("rm", "-q", str(f))
        else:
            f.unlink()
    changed = rewrite_paths(mapping)
    remove_empty_dirs(old_dirs)
    print(f"Done. Rewrote paths in {len(changed)} files. Next: python tools/check_paths.py")
    return 0


if __name__ == "__main__":
    sys.exit(main())
