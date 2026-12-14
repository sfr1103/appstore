#!/usr/bin/env python3
"""Pipeline helper: turn candidates.json into smoke input and prune failures.

Kept as a separate file so .cnb.yml / workflow yaml never has to embed a
heredoc (a dedented 'PY' terminator breaks a YAML block scalar).

Usage:
    python3 scripts/prepare_smoke.py --candidates candidates.json --out smoke-ok.json
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidates", default="candidates.json")
    ap.add_argument("--result", default="smoke-result.json")
    ap.add_argument("--apps", default="apps")
    ap.add_argument("--out", default="smoke-ok.json")
    args = ap.parse_args()

    cand_path = Path(args.candidates)
    if not cand_path.exists():
        Path(args.out).write_text("[]\n", encoding="utf-8")
        print("no candidates file; wrote empty result")
        return 0

    candidates = json.loads(cand_path.read_text(encoding="utf-8"))
    print(f"candidates: {len(candidates)}")
    if not candidates:
        Path(args.out).write_text("[]\n", encoding="utf-8")
        return 0

    result_path = Path(args.result)
    if not result_path.exists():
        # smoke test never ran / crashed: treat everything as failed, prune nothing
        print("smoke result missing; nothing passes")
        Path(args.out).write_text("[]\n", encoding="utf-8")
        return 0

    results = json.loads(result_path.read_text(encoding="utf-8"))
    ok, bad = [], []
    for r in results:
        (ok if r.get("ok") else bad).append(r)

    for b in bad:
        p = Path(args.apps) / b["app"] / b["version"]
        if p.exists():
            shutil.rmtree(p)
            print(f"removed failed version dir: {p}")

    Path(args.out).write_text(json.dumps(ok, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"passed {len(ok)} / {len(results)}")

    # A build that produced candidates but passed none should fail loudly.
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
