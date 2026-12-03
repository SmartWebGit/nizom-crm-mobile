#!/usr/bin/env python3
"""Stop hook: before Claude ends its turn, run the two fast project scripts if code changed.

The scripts are `tool/check_design.py --all` (about 1 s) and `tool/check_l10n.py` (instant): the
same ones CI runs. CI finds a violation 8 minutes after the push; here it is found in a second,
while Claude is still working on it. They run only when the branch changed something under `lib/`
or `tool/`, in the working tree or in commits that `origin/main` does not have yet.

When a check is red the hook exits with 2, which keeps Claude working and shows it the output. It
does that **once** per stop: Claude Code sets `stop_hook_active` on the next stop, and then the hook
lets it end, so a check that cannot be fixed never traps the session in a loop.

It is not a replacement for `/check` (no `dart format`, `flutter analyze` or `flutter test`: they
are slow). Any problem inside the hook itself ends in exit 0.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

CHECKS = [
    ("tool/check_design.py --all", ["tool/check_design.py", "--all"]),
    ("tool/check_l10n.py", ["tool/check_l10n.py"]),
]
WATCHED = ("lib/", "tool/")
MAX_LINES = 40


def _git(root: Path, *args: str) -> str:
    """Output of a git command, or '' when it fails (not a repository, no such ref)."""
    try:
        run = subprocess.run(
            ["git", *args], cwd=root, capture_output=True, text=True, timeout=20, check=False
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return run.stdout if run.returncode == 0 else ""


def changed_files(root: Path) -> set:
    """Files changed in the working tree and in the commits of this branch that main lacks."""
    files = set()
    for line in _git(root, "status", "--porcelain").splitlines():
        path = line[3:]
        files.add(path.split(" -> ")[-1].strip('"'))
    base = _git(root, "merge-base", "HEAD", "origin/main").strip()
    if base:
        files.update(_git(root, "diff", "--name-only", base, "HEAD").split())
    return files


def failed_checks(root: Path) -> list:
    failures = []
    for name, args in CHECKS:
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
            lines = (run.stdout + run.stderr).strip().splitlines()
            failures.append(f"{name}\n" + "\n".join(lines[:MAX_LINES]))
    return failures


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (ValueError, OSError):
        payload = {}
    if payload.get("stop_hook_active"):
        return 0

    root = Path(os.environ.get("CLAUDE_PROJECT_DIR") or payload.get("cwd") or ".")
    if not (root / "tool" / "check_design.py").is_file():
        return 0
    if not any(path.startswith(WATCHED) for path in changed_files(root)):
        return 0

    failures = failed_checks(root)
    if not failures:
        return 0
    print(
        "Быстрые проверки проекта красные. Почини причину (не глуши правило) и заверши ответ.\n\n"
        + "\n\n".join(failures),
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    sys.exit(main())
