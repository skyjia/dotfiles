#!/usr/bin/env python3
"""Manage the official dws skill bundle at ~/.dws/skills/multi and strip
dws's per-agent skill injections.

On this machine Skillshare owns skill distribution: ~/.dws/skills/multi is
linked as the `_dws` source and the 16 dingtalk-* skills stay disabled in
.skillignore until individually enabled. dws is kept out of the business
entirely: install with `curl .../install.sh | DWS_NO_SKILLS=1 sh` (the var
must be on the sh side of the pipe) and upgrade with
`dws upgrade --skip-skills -y` (both verified zero-side-effect on v1.0.73).

Modes
-----
  dws-bundle-refresh.py                    refresh: materialize the bundle
      1. `dws skill setup --target agents --yes` -- official primitive that
         writes the binary-embedded skill set into the unified location
         ~/.agents/skills ONLY (no per-agent adaptation), and records
         ~/.dws/skills-state.json.
      2. Copy each canonical skill into ~/.dws/skills/multi (same layout the
         installer's cache step produces).
      3. Detach: remove the canonical copies again, leaving only the bundle.

  dws-bundle-refresh.py --detach-only      only run step 3 -- the recovery
      path after an accidental bare `dws upgrade` / `dws skill setup`
      re-injected skills into agent dirs.

  add --dry-run to preview without writing anything.

Detach safety rules (kept from the original standalone tool):
* only names listed in skills-state.json official_skills/managed_skills;
* only directories listed in multi_targets;
* a symlink is removed only when its realpath is exactly <canonical>/<name>;
* canonical real dirs are moved to ~/.dws/skill-backups/detach-<UTC ts>/,
  never deleted;
* anything unexpected is reported and left alone (exit stays 0 in detach).
"""

import argparse
import json
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

DWS_HOME = Path.home() / ".dws"
STATE_PATH = DWS_HOME / "skills-state.json"
AGENTS = Path.home() / ".agents" / "skills"
BUNDLE = DWS_HOME / "skills" / "multi"


def load_state():
    if not STATE_PATH.exists():
        print(f"no state file at {STATE_PATH}; nothing dws registered")
        return None
    return json.loads(STATE_PATH.read_text(encoding="utf-8"))


def detach(apply: bool) -> int:
    state = load_state()
    if state is None:
        return 0
    names = set(state.get("official_skills") or [])
    for entry in state.get("managed_skills") or []:
        if entry.get("name"):
            names.add(entry["name"])
    pairs = []
    for entry in state.get("multi_targets") or []:
        path, canonical = entry.get("path"), entry.get("canonical")
        if path and canonical:
            pairs.append((Path(path), Path(canonical)))
        else:
            print(f"WARN: multi_targets entry missing path/canonical: {entry}")
    if not names or not pairs:
        print("state lists no official skills/targets; nothing to detach")
        return 0

    verb = "detach" if apply else "would detach"
    print(f"{verb} {len(names)} official skill(s) across {len(pairs)} target dir(s)")
    removed, moved, skipped = 0, 0, []
    backup_dir = None
    if apply:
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
                if apply:
                    entry.unlink()
                removed += 1
            elif entry.is_dir():
                if target != canonical:
                    skipped.append((str(entry), "real dir outside the canonical target"))
                    continue
                print(f"  move-to-backup {entry}")
                if apply:
                    dst = backup_dir / canonical.parent.name / name
                    dst.parent.mkdir(parents=True, exist_ok=True)
                    shutil.move(str(entry), str(dst))
                moved += 1
            elif entry.exists():
                skipped.append((str(entry), "unexpected plain file, not managed by dws"))

    tail = f"moved to {backup_dir}" if apply else "would move to backup"
    print(f"detach: {removed} link(s), {moved} canonical dir(s) {tail}")
    for path, why in skipped:
        print(f"SKIP (left untouched): {path} -- {why}")
    return 0


def refresh(dry_run: bool) -> int:
    cmd = ["dws", "skill", "setup", "--target", "agents", "--yes"]
    if dry_run:
        cmd.append("--dry-run")
        print(f"would run: {' '.join(cmd)}")
    else:
        subprocess.run(cmd, check=True)

    state = load_state()
    names = sorted((state or {}).get("official_skills") or [])
    if not names:
        print("no official skills in state; refusing to copy", file=sys.stderr)
        return 1

    missing = 0
    for name in names:
        src, dst = AGENTS / name, BUNDLE / name
        if not src.is_dir():
            print(f"SKIP: canonical dir missing for {name}", file=sys.stderr)
            missing += 1
            continue
        print(f"  {'would cache' if dry_run else 'cached'} {name}")
        if not dry_run:
            BUNDLE.mkdir(parents=True, exist_ok=True)
            if dst.exists():
                shutil.rmtree(dst)
            shutil.copytree(src, dst)
    rc = detach(not dry_run)
    if not dry_run:
        cached = sum(1 for n in names if (BUNDLE / n / "SKILL.md").exists())
        print(f"bundle ready: {cached}/{len(names)} skills at {BUNDLE}")
        return 0 if cached == len(names) and not missing else 1
    return rc


def main() -> int:
    ap = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    ap.add_argument("--detach-only", action="store_true",
                    help="only strip dws injections (recovery mode), no setup/cache")
    ap.add_argument("--dry-run", action="store_true", help="preview, write nothing")
    args = ap.parse_args()
    if args.detach_only:
        return detach(not args.dry_run)
    return refresh(args.dry_run)


if __name__ == "__main__":
    sys.exit(main())
