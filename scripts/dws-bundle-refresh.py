#!/usr/bin/env python3
"""Materialize the official dws skill bundle at ~/.dws/skills/multi.

On this machine Skillshare owns skill distribution: the bundle directory
is linked into skillshare as the `_dws` source, and individual
dingtalk-* skills are enabled on demand. dws only writes this cache as a
side effect of installing skills into every agent directory (the
installer's cache step) or of a full `dws upgrade` -- both unacceptable.

This script reproduces the cache step from official primitives, with no
per-agent injection:

  1. `dws skill setup --target agents --yes` -- writes the binary-embedded
     skill set into the unified location ~/.agents/skills only, and
     records ~/.dws/skills-state.json.
  2. Copy each canonical skill into ~/.dws/skills/multi (same layout the
     installer caches, so the skillshare source path stays stable).
  3. `dws-detach.py --apply` -- strips the canonical copies again using
     the state file, leaving only the bundle.

Run it after a `dws upgrade` (whose --skip-skills keeps the bundle
untouched), then `skillshare sync`. All _dws skills stay disabled until
individually enabled, so refreshing the bundle loads nothing anywhere.
"""

import json
import shutil
import subprocess
import sys
from pathlib import Path

AGENTS = Path.home() / ".agents" / "skills"
STATE = Path.home() / ".dws" / "skills-state.json"
BUNDLE = Path.home() / ".dws" / "skills" / "multi"
DETACH = Path(__file__).resolve().parent / "dws-detach.py"


def main():
    subprocess.run(["dws", "skill", "setup", "--target", "agents", "--yes"], check=True)

    names = json.loads(STATE.read_text(encoding="utf-8")).get("official_skills") or []
    if not names:
        print("skills-state.json lists no official_skills; refusing to copy", file=sys.stderr)
        return 1

    BUNDLE.mkdir(parents=True, exist_ok=True)
    for name in sorted(names):
        src, dst = AGENTS / name, BUNDLE / name
        if not src.is_dir():
            print(f"SKIP: canonical dir missing for {name}", file=sys.stderr)
            continue
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(src, dst)
        print(f"  cached {name}")

    subprocess.run([sys.executable, str(DETACH), "--apply"], check=True)
    cached = sorted(p.name for p in BUNDLE.iterdir() if (p / "SKILL.md").exists())
    print(f"bundle ready: {len(cached)}/{len(names)} skills at {BUNDLE}")
    return 0 if len(cached) == len(names) else 1


if __name__ == "__main__":
    sys.exit(main())
