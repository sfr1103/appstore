#!/usr/bin/env python3
"""Validate the app packages touched by an update run.

Reads candidates.json (the output of collect_candidates.py), runs the official
1Panel package validator on each app that actually got a new version directory,
and exits non-zero if any of them is malformed.

Keeping this as its own file means the workflow YAML stays heredoc-free.

Usage:
    python3 scripts/validate_changed.py --candidates candidates.json --apps apps
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

VALIDATOR = Path("tools/1Panel-appstore-skills-main/scripts/validate_app_package.py")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidates", default="candidates.json")
    ap.add_argument("--apps", default="apps")
    args = ap.parse_args()

    cand_path = Path(args.candidates)
    if not cand_path.exists():
        print(f"no candidates file: {cand_path}")
        return 0

    candidates = json.loads(cand_path.read_text(encoding="utf-8"))
    apps_root = Path(args.apps)

    touched: list[str] = []
    for c in candidates:
        app = c["app"]
        version_dir = apps_root / app / c["version"]
        if not version_dir.is_dir():
            print(f"skip {app}/{c['version']} (not created)")
            continue
        if app not in touched:
            touched.append(app)

    if not touched:
        print("nothing to validate")
        return 0

    if not VALIDATOR.is_file():
        print(f"validator not found: {VALIDATOR}")
        return 1

    failed = []
    for app in touched:
        proc = subprocess.run(
            [sys.executable, str(VALIDATOR), str(apps_root / app)],
            capture_output=True,
            text=True,
        )
        out = (proc.stdout or "") + (proc.stderr or "")
        if proc.returncode != 0:
            failed.append(app)
            print(f"FAIL {app}")
            print(out.strip()[-2000:])
        else:
            print(f"OK   {app}")
            warnings = [line for line in out.splitlines() if line.startswith("warning:")]
            for w in warnings[:5]:
                print(f"     {w}")

    if failed:
        print(f"\n{len(failed)} app(s) failed validation: {', '.join(failed)}")
        return 1
    print(f"\nall {len(touched)} touched app(s) valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())