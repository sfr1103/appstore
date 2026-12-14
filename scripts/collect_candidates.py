#!/usr/bin/env python3
"""Extract the update candidates from check_updates.py output.

Separate file so pipeline YAML never needs an inline heredoc.

Usage:
    python3 scripts/collect_candidates.py --updates updates.json --out candidates.json
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--updates", default="updates.json")
    ap.add_argument("--out", default="candidates.json")
    args = ap.parse_args()

    updates = json.loads(Path(args.updates).read_text(encoding="utf-8"))
    cands = [
        {
            "app": u["app"],
            "version": u["next_tag"].lstrip("v") if u["next_tag"].startswith("v") else u["next_tag"],
            "current_dir": u["current_dir"],
            "next_tag": u["next_tag"],
        }
        for u in updates
        if u.get("status") == "update"
    ]
    Path(args.out).write_text(json.dumps(cands, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"candidates: {len(cands)}")
    for c in cands:
        print(f"  {c['app']}: {c['current_dir']} -> {c['next_tag']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
