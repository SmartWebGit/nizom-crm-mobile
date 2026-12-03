#!/usr/bin/env python3
"""PreToolUse hook: keeps Claude away from the project's secret files.

Secret here means: `.env*`, `android/key.properties`, `*.jks`, `*.keystore` and the build-key
files of `env/` (`env/prod.json` holds SENTRY_DSN and the server address). `env/example.json`
is the only safe one. `permissions.deny` in settings.json covers the Read tool; this hook covers
the rest: a shell command (`cat`, `grep`, `sed`, `base64`, `python -c`) and the Grep tool. Glob only
lists names, so it is not guarded.

A build may still *use* a key file without printing it: `--dart-define-from-file=env/prod.json`
is let through.

It guards against accidents, not against a determined person: a glob (`.e*`) or an encoded path
gets past it. Exit code 2 blocks the call and sends stderr to Claude. Any problem inside the hook
itself ends in exit 0: a broken guard must not stop the work.
"""
import json
import re
import sys

# A path starts after whitespace, a quote, `=`, a redirect or a bracket, and ends before the same.
_START = r"""(?:^|[\s'"=<>(,:;|&`{])"""
_END = r"""(?=$|[\s'")>;|&,:`}])"""

# Name characters, with `*` and `?` so that a mask (`cat env/*`, `cat .env*`, `cat *.jks`) is caught too.
_NAME = r"[\w.*?-]"

PROTECTED = re.compile(
    _START
    + r"""
    (?:
        (?:[\w.~$-]*/)*\.env(?:[.*?]"""
    + _NAME
    + r"""*)?                      # .env  .env.local  .env*  dir/.env
      | (?:[\w.~$-]*/)*key\.properties                         # android/key.properties
      | (?:[\w.~$-]*/)*"""
    + _NAME
    + r"""+\.(?:jks|keystore)               # upload.jks  *.jks  dir/release.keystore
      | (?:\./|\$\{?CLAUDE_PROJECT_DIR\}?/|[\w./~-]*nizom-crm-mobile/)?
        env/(?!example\.json"""
    + _END
    + r""")"""
    + _NAME
    + r"""+                  # env/prod.json  env/dev.json  env/*
    )
    """
    + _END,
    re.VERBOSE,
)

# `flutter build ... --dart-define-from-file=env/prod.json` reads the keys into the build and prints
# nothing, so that one use of an `env/` file is allowed.
BUILD_USE = re.compile(r"--dart-define-from-file[=\s]+\S*\benv/\S+")

MESSAGE = (
    "Заблокировано (guard_secrets.py): команда трогает файл с секретами "
    "(.env*, key.properties, *.jks, *.keystore, env/*.json кроме env/example.json). "
    "Не читай и не печатай его. Нужно значение или проверка: скажи владельцу, он сделает сам. "
    "Сборке ключи можно отдавать так: --dart-define-from-file=env/<имя>.json. "
    "Искать текст в коде можно инструментом Grep: его шаблон не проверяется."
)


def _targets(tool: str, args: dict) -> list:
    """The strings of this tool call that can name a file."""
    if tool == "Bash":
        return [BUILD_USE.sub("", str(args.get("command") or ""))]
    if tool == "Read":
        return [str(args.get("file_path") or "")]
    if tool == "Grep":
        return [str(args.get("path") or ""), str(args.get("glob") or "")]
    return []


def main() -> int:
    try:
        payload = json.load(sys.stdin)
        tool = str(payload.get("tool_name") or "")
        args = payload.get("tool_input") or {}
        targets = _targets(tool, args)
    except (ValueError, OSError, AttributeError, TypeError):
        return 0

    if any(PROTECTED.search(text) for text in targets):
        print(MESSAGE, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
