#!/usr/bin/env python3
"""Build the commit message for an update run.

The first line becomes the commit subject, the rest the body:

    chore(apps): 自动更新 2 个应用
    - cloudreve-new: 4.34.0
    - taosync: 0.5.2

Usage:
    python3 scripts/summarize.py --ok candidates.json
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ok", default="candidates.json", help="pass list (candidates.json or smoke-ok.json)")
    args = ap.parse_args()

    path = Path(args.ok)
    if not path.exists():
        print("no updates")
        return 0
    ok = json.loads(path.read_text(encoding="utf-8"))
    if not ok:
        print("no updates")
        return 0

    apps = ", ".join(f"{r['app']} {r['version']}" for r in ok)
    print(f"chore(apps): 自动更新 {len(ok)} 个应用")
    print()
    for r in ok:
        print(f"- {r['app']}: {r['version']}")
    print()
    print(f"上游镜像新 tag：{apps}")
    return 0


if __name__ == "__main__":
    sys.exit(main())