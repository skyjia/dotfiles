#!/usr/bin/env python3
"""Strip dws-injected official skills out of AI agent directories.

`dws upgrade` / `dws skill setup` inject the bundled official dingtalk-*
skills into every detected agent directory and record the result in
~/.dws/skills-state.json (official_skills, managed_skills, multi_targets).
These injections bypass Skillshare; this script removes them again using
that state file as the only allowlist -- it never globs directory names,
so market or user skills that merely start with "dingtalk-" are left alone.

Safety:
* only names in official_skills/managed_skills are considered;
* only directories in multi_targets are visited;
* symlinks are removed only when their realpath is exactly
  <canonical>/<name> (dangling links to that path are removed too);
* the canonical real dir is never deleted: with --apply it is moved to
  ~/.dws/skill-backups/detach-<UTC timestamp>/;
* anything unexpected is skipped with a warning (exit stays 0, so the
  script is safe to chain after `dws upgrade`).

Usage: dws-detach.py [--dry-run | --apply]   (default: --dry-run)
"""

import argparse
import json
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

DWS_HOME = Path.home() / ".dws"
STATE_PATH = DWS_HOME / "skills-state.json"


def load_state():
    if not STATE_PATH.exists():
        print(f"no state file at {STATE_PATH}; nothing dws registered")
        return None
    with STATE_PATH.open(encoding="utf-8") as fh:
        return json.load(fh)


def official_names(state):
    names = set(state.get("official_skills") or [])
    for entry in state.get("managed_skills") or []:
        if entry.get("name"):
            names.add(entry["name"])
    return names


def target_dirs(state):
    pairs = []
    for entry in state.get("multi_targets") or []:
        path, canonical = entry.get("path"), entry.get("canonical")
        if path and canonical:
            pairs.append((Path(path), Path(canonical)))
        else:
            print(f"WARN: multi_targets entry missing path/canonical: {entry}")
    return pairs


def move_to_backup(src, dst):
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(src), str(dst))


def main():
    ap = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", dest="apply", action="store_false",
                      help="preview only (default)")
    mode.add_argument("--apply", dest="apply", action="store_true",
                      help="remove links / move canonical dirs to backup")
    ap.set_defaults(apply=False)
    args = ap.parse_args()

    state = load_state()
    if state is None:
        return 0
    names = official_names(state)
    if not names:
        print("state file lists no official skills; nothing to detach")
        return 0
    pairs = target_dirs(state)
    if not pairs:
        print("state file lists no multi_targets; nothing to detach")
        return 0

    verb = "detach" if args.apply else "would detach"
    print(f"{verb} {len(names)} official skill(s) across {len(pairs)} target director(ies)")

    removed_links, moved_dirs, skipped = 0, 0, []
    backup_dir = None
    if args.apply:
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        backup_dir = DWS_HOME / "skill-backups" / f"detach-{stamp}"

    for target, canonical in pairs:
        if not target.is_dir():
            continue
        for name in sorted(names):
            entry = target / name
            if entry.is_symlink():
                try:
                    real = entry.resolve()
                except OSError as exc:
                    skipped.append((str(entry), f"symlink unresolvable: {exc}"))
                    continue
                if real != canonical / name:
                    skipped.append((str(entry), f"symlink points elsewhere: {real}"))
                    continue
                print(f"  unlink {entry}")
                if args.apply:
                    entry.unlink()
                removed_links += 1
            elif entry.is_dir():
                if target != canonical:
                    skipped.append((str(entry), "real directory outside the canonical target"))
                    continue
                print(f"  move-to-backup {entry}")
                if args.apply:
                    move_to_backup(entry, backup_dir / canonical.parent.name / name)
                moved_dirs += 1
            elif entry.exists():
                skipped.append((str(entry), "unexpected plain file, not managed by dws"))

    tail = f"moved to {backup_dir}" if args.apply else "would move to backup"
    print(f"summary: {removed_links} link(s) {verb}, {moved_dirs} canonical dir(s) {tail}")
    for path, why in skipped:
        print(f"SKIP (left untouched): {path} -- {why}")
    if not args.apply and (removed_links or moved_dirs):
        print("this was a dry run; rerun with --apply")
    return 0


if __name__ == "__main__":
    sys.exit(main())
