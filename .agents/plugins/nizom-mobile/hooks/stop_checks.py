#!/usr/bin/env python3
"""Antigravity Stop hook: runs fast project checks (design, l10n, sounds) if code changed.

Runs once per turn (skips when `continuationActive` is true or on non-normal termination)
so a broken check never loops. Speaks Antigravity's JSON stdin/stdout hook protocol.
"""
import json
import subprocess
import sys
from pathlib import Path

WATCHED_CODE = ("lib/", "tool/")
WATCHED_SOUNDS = ("assets/sounds/", "tool/build_sounds.py", "lib/core/sound/")
MAX_LINES = 40


def _git(root: Path, *args: str) -> str:
    try:
        run = subprocess.run(
            ["git", *args],
            cwd=root,
            capture_output=True,
            text=True,
            timeout=20,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return run.stdout if run.returncode == 0 else ""


def changed_files(root: Path) -> set[str]:
    files: set[str] = set()
    for line in _git(root, "status", "--porcelain").splitlines():
        if len(line) < 4:
            continue
        path = line[3:].split(" -> ")[-1].strip('"').replace("\\", "/")
        files.add(path)
    base = _git(root, "merge-base", "HEAD", "origin/main").strip()
    if base:
        for path in _git(root, "diff", "--name-only", base, "HEAD").splitlines():
            files.add(path.strip().replace("\\", "/"))
    return files


def failed_checks(root: Path, checks: list[tuple[str, list[str]]]) -> list[str]:
    failures: list[str] = []
    for name, args in checks:
        try:
            run = subprocess.run(
                [sys.executable, *args],
                cwd=root,
                capture_output=True,
                text=True,
                timeout=60,
                check=False,
            )
        except (OSError, subprocess.SubprocessError):
            continue
        if run.returncode != 0:
            lines = (run.stdout + "\n" + run.stderr).strip().splitlines()
            failures.append(f"{name}\n" + "\n".join(lines[:MAX_LINES]))
    return failures


def _resolve_root(payload: dict) -> Path:
    cwd = payload.get("cwd")
    if isinstance(cwd, str) and cwd:
        return Path(cwd)
    workspaces = payload.get("workspacePaths")
    if isinstance(workspaces, list) and workspaces:
        return Path(str(workspaces[0]))
    return Path.cwd()


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (ValueError, OSError):
        payload = {}

    if payload.get("continuationActive"):
        print("{}")
        return 0

    reason = str(payload.get("terminationReason") or "")
    if reason and reason != "NO_TOOL_CALL":
        print("{}")
        return 0

    root = _resolve_root(payload)
    if not (root / "tool" / "check_design.py").is_file():
        print("{}")
        return 0

    changed = changed_files(root)
    checks: list[tuple[str, list[str]]] = []
    if any(path.startswith(WATCHED_CODE) for path in changed):
        checks.append(("tool/check_design.py --all", ["tool/check_design.py", "--all"]))
        checks.append(("tool/check_l10n.py", ["tool/check_l10n.py"]))
    if any(path.startswith(WATCHED_SOUNDS) for path in changed) and (
        root / "tool" / "check_sounds.py"
    ).is_file():
        checks.append(("tool/check_sounds.py", ["tool/check_sounds.py"]))

    if not checks:
        print("{}")
        return 0

    failures = failed_checks(root, checks)
    if not failures:
        print("{}")
        return 0

    msg = (
        "Быстрые проверки проекта красные. Исправь причину (не глуши правило) и заверши ответ.\n\n"
        + "\n\n".join(failures)
    )
    print(json.dumps({"decision": "continue", "reason": msg}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
