#!/usr/bin/env python3
"""Backfill historical version dirs for apps that have compatible upstream tags.

Rule: only versions within the SAME MAJOR version as the current one are
backfilled. Older majors are skipped because upstream changed the compose
structure (services, env vars, ports) between majors — reusing today's compose
for a v1.x image would produce an installable-looking but broken package.

Each backfilled dir is a copy of the current version dir with the image tag
rewritten; README/logo/data.yml stay identical.

Usage (from workspace root):
    python3 scripts/backfill_history.py --apps apps --dry-run
    python3 scripts/backfill_history.py --apps apps
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import ssl
import sys
import urllib.request
from pathlib import Path

SEM = re.compile(r"v?(\d+(?:\.\d+)+)(?:-(\w.*))?$")
EXTRA_DIRS = {"scripts", "data", "config", "downloads", "pic"}


def ghcr_tags(repo: str) -> list[str]:
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    tok = json.load(
        urllib.request.urlopen(
            urllib.request.Request(
                f"https://ghcr.io/token?scope=repository%3A{repo}:pull&service=ghcr.io",
                headers={"User-Agent": "x"},
            ),
            context=ctx,
        )
    )["token"]
    tags: list[str] = []
    url: str | None = f"https://ghcr.io/v2/{repo}/tags/list?n=200"
    pages = 0
    while url and pages < 80:
        r = urllib.request.urlopen(
            urllib.request.Request(url, headers={"Authorization": f"Bearer {tok}", "User-Agent": "x"}),
            context=ctx,
        )
        tags += json.loads(r.read()).get("tags") or []
        pages += 1
        m = re.search(r'<([^>]+)>; rel="next"', r.headers.get("Link") or "")
        url = m.group(1) if m else None
        if url and url.startswith("/"):
            url = "https://ghcr.io" + url
    return tags


def dockerhub_tags(repo: str) -> list[str]:
    """Docker Hub tags. Uses the public v2 API (works over TLS normally)."""
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    tags: list[str] = []
    url = f"https://hub.docker.com/v2/repositories/{repo}/tags?page_size=100"
    pages = 0
    while url and pages < 30:
        r = urllib.request.urlopen(
            urllib.request.Request(url, headers={"User-Agent": "x", "Accept": "application/json"}),
            context=ctx,
        )
        d = json.loads(r.read())
        tags += [x["name"] for x in d.get("results", [])]
        url = d.get("next")
        pages += 1
    return tags


def get_tags(image: str) -> list[str] | None:
    """Return tags for a supported registry, else None."""
    if image.startswith("ghcr.io/"):
        return ghcr_tags(image.split("ghcr.io/", 1)[1].rsplit(":", 1)[0])
    if image.startswith("docker.io/") or (
        "/" in image and "." not in image.split("/")[0] and not image.startswith("ghcr.io")
    ):
        repo = image.split("docker.io/", 1)[-1].rsplit(":", 1)[0]
        return dockerhub_tags(repo)
    return None


def nums(s: str) -> list[int]:
    return [int(x) for x in re.findall(r"\d+", s)]


def version_dirs(app: Path) -> list[str]:
    return [p.name for p in app.iterdir() if p.is_dir() and p.name not in EXTRA_DIRS]


def image_of(app: Path, ver: str) -> str:
    c = app / ver / "docker-compose.yml"
    for line in c.read_text(encoding="utf-8").splitlines():
        s = line.strip()
        if s.startswith("image:"):
            return s.split("image:", 1)[1].strip().strip("\"'")
    raise ValueError(f"no image in {c}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--apps", default="apps")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--out", default="backfill-report.json")
    args = ap.parse_args()

    apps_root = Path(args.apps)
    report = []

    for app in sorted(p for p in apps_root.iterdir() if p.is_dir()):
        vers = version_dirs(app)
        if not vers:
            continue
        cur = max(vers, key=lambda v: nums(v))
        entry = {"app": app.name, "current": cur, "added": [], "skipped_reason": None}
        try:
            image = image_of(app, cur)
        except Exception as e:  # noqa: BLE001
            entry["skipped_reason"] = f"no image: {e}"
            report.append(entry)
            print(f"{app.name:16} SKIP ({entry['skipped_reason']})")
            continue

        try:
            tags = get_tags(image)
        except Exception as e:  # noqa: BLE001
            entry["skipped_reason"] = f"tag query failed: {type(e).__name__}"
            report.append(entry)
            print(f"{app.name:16} SKIP 查询失败（{type(e).__name__}）")
            continue
        if tags is None:
            entry["skipped_reason"] = "unsupported registry"
            report.append(entry)
            print(f"{app.name:16} SKIP 不支持的镜像源")
            continue

        if not re.match(r"v?\d", cur):
            entry["skipped_reason"] = f"non-version version dir ({cur})"
            report.append(entry)
            print(f"{app.name:16} SKIP 版本目录名不是版本号（{cur}）")
            continue

        cur_major = nums(cur)[0]
        # If the current version carries a build suffix (e.g. "3.10-ls122"),
        # only accept candidates carrying the same suffix family; otherwise
        # "v3.10-ls122" would be mis-read as plain "3.10".
        cur_suffix = None
        cm = SEM.fullmatch(cur)
        if cm and cm.group(2):
            cur_suffix = cm.group(2).split("-")[0]

        cand: set[str] = set()   # normalized dir names -> original tag
        for t in tags:
            m = SEM.fullmatch(t)
            if not m:
                continue
            t_suffix = m.group(2).split("-")[0] if m.group(2) else None
            if t_suffix != cur_suffix:
                continue
            nn = nums(m.group(1))
            if len(nn) < 2 or nn[0] != cur_major:
                continue
            # keep the FULL tag (minus leading v) so "3.10-ls122" stays intact
            cand.add(t.lstrip("v"))
        cand.discard(cur)

        have = {v.lstrip("v") for v in vers}
        todo = sorted([c for c in cand if c not in have], key=nums)
        if not todo:
            entry["skipped_reason"] = "no same-major history available"
            report.append(entry)
            print(f"{app.name:16} SKIP 无同大版本历史（当前 {cur}）")
            continue

        # whether the upstream image tags carry a leading "v" (decide once,
        # from the current image's tag, not from the dir name)
        cur_tag = image.rsplit(":", 1)[-1]
        use_v = cur_tag.startswith("v")

        for v in todo:
            dst = app / v
            if dst.exists():
                continue
            if not args.dry_run:
                shutil.copytree(app / cur, dst, dirs_exist_ok=True,
                                ignore=shutil.ignore_patterns(*EXTRA_DIRS, ".repo-source"))
                tag = f"v{v}" if use_v else v
                compose = dst / "docker-compose.yml"
                text = compose.read_text(encoding="utf-8")
                text = re.sub(r"^(\s*image:\s*)(.+)$",
                              lambda m: m.group(1) + m.group(2).strip().strip("\"'").rsplit(":", 1)[0] + ":" + tag,
                              text, count=1, flags=re.M)
                compose.write_text(text, encoding="utf-8")
            entry["added"].append(v)

        report.append(entry)
        print(f"{app.name:16} +{len(todo):2} 个: {todo[:6]}{' ...' if len(todo) > 6 else ''}")

    Path(args.out).write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    total = sum(len(e["added"]) for e in report)
    print(f"\n{'[dry-run] ' if args.dry_run else ''}共新增 {total} 个版本目录")
    return 0


if __name__ == "__main__":
    sys.exit(main())
