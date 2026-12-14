#!/usr/bin/env python3
"""Smoke-test newly added version dirs before they get committed.

For each candidate version dir: pull the image and start the container from the
generated compose (with a throwaway project name), wait for the container to
reach 'running' and stay there briefly, then tear everything down.

This catches the two failure modes that actually happen in practice:
  - the tag exists but the manifest cannot be pulled
  - the image starts and immediately crash-loops (bad config/env/data path)

Runs in a CI / build environment with docker available. Must not be used on the host that
serves the app: it uses ephemeral project names and random free ports.

Usage:
    python3 scripts/smoke_test.py --apps apps --versions smoke.json
"""

from __future__ import annotations

import argparse
import json
import os
import re
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

PASS_MARKERS = [
    "listening on port", "started", "listening at", "server started",
    "ready to accept", "you can now browse", "started on port", "started server",
    "http server listening", "running on http", "listening",
]


def free_port() -> int:
    with socket.socket() as s:
        s.bind(("", 0))
        return s.getsockname()[1]


def run(cmd: list[str], cwd: Path | None = None, timeout: int = 180, env: dict | None = None) -> tuple[int, str]:
    proc = subprocess.run(cmd, cwd=str(cwd) if cwd else None, capture_output=True, text=True,
                          timeout=timeout, env=env or os.environ.copy())
    return proc.returncode, (proc.stdout or "") + (proc.stderr or "")


def prepare_project(version_dir: Path, project: str) -> tuple[Path, dict[str, str]]:
    """Write a compose that has no unresolved ${VAR}s and uses a free host port."""
    text = (version_dir / "docker-compose.yml").read_text(encoding="utf-8")

    # 1Panel placeholders -> concrete values
    env = {
        "CONTAINER_NAME": project,
        "PANEL_APP_PORT_HTTP": str(free_port()),
        "PANEL_APP_ARIA2_PORT": str(free_port()),
        "PANEL_APP_ARIA2_UDP_PORT": str(free_port()),
        "PANEL_TORRENTING_PORT": str(free_port()),
        "PANEL_DHT_PORT": str(free_port()),
        "MEDIA_FOLDER_PATH": "/tmp/smoke-media",
        "USERNAME": "smoke",
        "PASSWORD": "smoke-test-password",
        "TZ": "Asia/Shanghai",
    }
    # any other ${X} -> harmless default so `compose config` can render.
    # Port-ish variables MUST get a valid number, otherwise compose rejects the
    # rendering with e.g. "invalid hostPort: smoke".
    for name in set(re.findall(r"\$\{([A-Za-z_][A-Za-z0-9_]*)(?::-[^}]*)?\}", text)):
        if name in env:
            continue
        env[name] = str(free_port()) if re.search(r"(PORT|_PORT|PORT_)$|^PANEL_APP_PORT", name, re.I) else "smoke"

    # rewrite ${VAR:-default} / ${VAR} into literal values to avoid compose needing an .env
    def repl(m: re.Match) -> str:
        return env.get(m.group(1), m.group(2) or "smoke")

    text = re.sub(r"\$\{([A-Za-z_][A-Za-z0-9_]*)(?::-([^}]*))?\}", repl, text)

    # Compose files target 1panel-network, which only exists on a real 1Panel host.
    # Swap it for a throwaway per-run bridge network so `up` can start.
    smoke_net = f"{project}_net"
    if "1panel-network" in text:
        text = text.replace("1panel-network", smoke_net)
        text = re.sub(rf"^(\s*)({smoke_net}):\n(\s*)external:\s*true",
                      rf"\1\2:\n\3name: \2", text, count=1, flags=re.M)

    tmp = Path(tempfile.mkdtemp(prefix=f"smoke-{project}-"))
    (tmp / "docker-compose.yml").write_text(text, encoding="utf-8")
    for d in ("data", "config", "downloads"):
        if (version_dir / d).is_dir():
            (tmp / d).mkdir(exist_ok=True)
    os.makedirs("/tmp/smoke-media", exist_ok=True)
    return tmp, env


def test_one(name: str, version_dir: Path) -> dict:
    project = f"smoke{re.sub(r'[^a-zA-Z0-9]', '', name)[:16]}"
    result = {"app": name, "version": version_dir.name, "ok": False}
    compose_dir = None
    try:
        compose_dir, env = prepare_project(version_dir, project)
        merged = {**os.environ, **env}

        rc, out = run(["docker", "compose", "-f", str(compose_dir / "docker-compose.yml"),
                       "-p", project, "pull", "--quiet"], cwd=compose_dir, timeout=900, env=merged)
        if rc != 0:
            result["error"] = "pull failed: " + out.strip()[-400:]
            return result

        rc, out = run(["docker", "compose", "-f", str(compose_dir / "docker-compose.yml"),
                       "-p", project, "up", "-d"], cwd=compose_dir, timeout=600, env=merged)
        if rc != 0:
            result["error"] = "up failed: " + out.strip()[-400:]
            return result

        # watch the primary container for a while
        cid = ""
        for _ in range(10):
            rc, out = run(["docker", "compose", "-f", str(compose_dir / "docker-compose.yml"),
                           "-p", project, "ps", "-q"], cwd=compose_dir, env=merged, timeout=60)
            ids = [x for x in out.split() if x]
            if ids:
                cid = ids[0]
                break
            time.sleep(2)
        if not cid:
            result["error"] = "no container created"
            return result

        crashed = None
        last_err = ""
        inspect_ok = False
        for i in range(25):  # ~50s
            time.sleep(2)
            # NOTE: RestartCount lives at the top level of the inspect document,
            # NOT under .State. Using {{.State.RestartCount}} makes docker inspect
            # fail with a Go template error ("map has no entry for key"), which
            # previously made every candidate look crashed.
            rc, out = run(["docker", "inspect", "-f",
                           "{{.State.Status}}|{{.RestartCount}}|{{.State.ExitCode}}|{{.State.OOMKilled}}", cid])
            if rc != 0:
                # inspect itself failed (container gone, or template error) — retry
                # rather than reporting a bogus crash.
                last_err = out.strip()[-200:]
                continue
            inspect_ok = True
            parts = (out.strip().split("|") + ["", "", "", ""])[:4]
            status, restarts, exit_code = parts[0], parts[1], parts[2]
            logs = ""
            if status not in ("running",) or int(restarts or 0) > 0:
                _, logs = run(["docker", "logs", "--tail", "60", cid])
                crashed = f"status={status} restarts={restarts} exit={exit_code}\n{logs.strip()[-500:]}"
                break

        if crashed:
            result["error"] = crashed
            return result
        if not inspect_ok:
            # Never observed a healthy inspect result: cannot claim success.
            result["error"] = f"inspect never succeeded: {last_err}"
            return result

        _, logs = run(["docker", "logs", "--tail", "80", cid])
        result["ok"] = True
        result["logs_tail"] = logs.strip()[-800:]
        if not any(m in logs.lower() for m in PASS_MARKERS):
            result["note"] = "container stayed up but no startup marker found in logs; treated as pass"
        return result
    except Exception as e:  # noqa: BLE001
        result["error"] = f"{type(e).__name__}: {e}"
        return result
    finally:
        try:
            if compose_dir:
                run(["docker", "compose", "-f", str(compose_dir / "docker-compose.yml"),
                     "-p", project, "down", "-v", "--remove-orphans"], cwd=compose_dir, timeout=180,
                    env={**os.environ})
        except Exception:  # noqa: BLE001
            pass


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--apps", default="apps")
    ap.add_argument("--versions", default="smoke.json")
    ap.add_argument("--out", default="smoke-result.json")
    args = ap.parse_args()

    targets = json.loads(Path(args.versions).read_text(encoding="utf-8"))
    apps_root = Path(args.apps)
    results = []
    for t in targets:
        vdir = apps_root / t["app"] / t["version"]
        print(f"== testing {t['app']}/{t['version']}", flush=True)
        r = test_one(t["app"], vdir)
        print(f"   ok={r['ok']}" + (f"  err={r['error'][:200]}" if r.get("error") else ""), flush=True)
        results.append(r)

    Path(args.out).write_text(json.dumps(results, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    bad = [r for r in results if not r["ok"]]
    print(f"\n{len(results) - len(bad)}/{len(results)} passed")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
