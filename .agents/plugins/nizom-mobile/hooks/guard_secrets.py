#!/usr/bin/env python3
"""Antigravity PreToolUse hook: blocks reading or printing project secret files.

Guards `.env*`, `android/key.properties`, `*.jks`, `*.keystore`, and `env/*.json`
(except `env/example.json`), while allowing `--dart-define-from-file=env/*.json`
during builds. Speaks Antigravity's JSON stdin/stdout hook protocol.
"""
import json
import re
import sys

_START = r"""(?:^|[\s'"=<>(,:;|&`{])"""
_END = r"""(?=$|[\s'")>;|&,:`}])"""
_NAME = r"[\w.*?-]"

PROTECTED = re.compile(
    _START
    + r"""
    (?:
        (?:[\w.~$:-]*/)*\.env(?:[.*?]"""
    + _NAME
    + r"""*)?
      | (?:[\w.~$:-]*/)*key\.properties
      | (?:[\w.~$:-]*/)*"""
    + _NAME
    + r"""+\.(?:jks|keystore)
      | (?:[\w.~$:-]*/)*env/(?!example\.json"""
    + _END
    + r""")"""
    + _NAME
    + r"""+
    )
    """
    + _END,
    re.VERBOSE | re.IGNORECASE,
)

BUILD_USE = re.compile(r"--dart-define-from-file[=\s]+\S*\benv/\S+", re.IGNORECASE)

REASON = (
    "Заблокировано (nizom-guard-secrets): обращение к файлу с секретами "
    "(.env*, key.properties, *.jks, *.keystore, env/*.json кроме env/example.json). "
    "Не читай и не печатай его. Для сборки используй --dart-define-from-file=env/<имя>.json."
)


def _normalize(value: str) -> str:
    return value.replace("\\", "/")


def _targets(tool_name: str, args: dict) -> list[str]:
    if tool_name == "run_command":
        cmd = _normalize(str(args.get("CommandLine") or args.get("commandLine") or ""))
        return [BUILD_USE.sub("", cmd)]
    if tool_name == "read_file":
        path = _normalize(str(args.get("Path") or args.get("path") or ""))
        return [path]
    return []


def main() -> int:
    try:
        payload = json.load(sys.stdin)
        tool_call = payload.get("toolCall") or {}
        tool_name = str(tool_call.get("name") or "")
        args = tool_call.get("args") or {}
        targets = _targets(tool_name, args)
    except (ValueError, OSError, AttributeError, TypeError):
        print("{}")
        return 0

    if any(PROTECTED.search(text) for text in targets):
        print(json.dumps({"decision": "deny", "reason": REASON}, ensure_ascii=False))
        return 0

    print("{}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
