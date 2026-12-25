#!/usr/bin/env python3
"""Antigravity PostToolUse hook: runs `dart format` on edited or written .dart files."""
import json
import shutil
import subprocess
import sys
from pathlib import Path

SKIP_PARTS = ("app_localizations",)


def main() -> int:
    try:
        payload = json.load(sys.stdin)
        tool_call = payload.get("toolCall") or {}
        args = tool_call.get("args") or {}
        raw_path = str(args.get("Path") or args.get("path") or "")
    except (ValueError, OSError, AttributeError, TypeError):
        print("{}")
        return 0

    if raw_path:
        path = Path(raw_path)
        if (
            path.suffix == ".dart"
            and not any(part in path.name for part in SKIP_PARTS)
            and path.is_file()
        ):
            dart = shutil.which("dart")
            if dart is not None:
                try:
                    subprocess.run(
                        [dart, "format", str(path)],
                        check=False,
                        capture_output=True,
                        timeout=30,
                    )
                except (OSError, subprocess.SubprocessError):
                    pass

    print("{}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
