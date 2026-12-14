"""List every tag of a Docker Hub repository (paginated).

Used by the temporary inspect-dockerhub workflow, and handy locally when the
machine can reach hub.docker.com.

Usage:
    python3 scripts/list_dockerhub_tags.py eureka6688/pixhelf
"""

from __future__ import annotations

import json
import sys
import urllib.request


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: list_dockerhub_tags.py <owner/repo>")
        return 2
    repo = sys.argv[1]
    tags: list[str] = []
    url = f"https://hub.docker.com/v2/repositories/{repo}/tags?page_size=100"
    pages = 0
    while url and pages < 30:
        req = urllib.request.Request(url, headers={"User-Agent": "1panel-updater"})
        with urllib.request.urlopen(req, timeout=30) as r:
            d = json.load(r)
        tags += [x["name"] for x in d.get("results", [])]
        url = d.get("next")
        pages += 1
    print(f"repo={repo} total={len(tags)}")
    for t in sorted(tags):
        print(f"  {t}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
