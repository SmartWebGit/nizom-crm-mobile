"""Review of the Tajik texts: which strings still wait for a native speaker, and marking them done.

A new string gets "Tajik needs review" in the description of its `@key` in `lib/l10n/app_ru.arb`
(the template, see `/add-l10n`). This tool shows those strings in small batches, applies the
owner's answers to `app_tg.arb` and replaces the flag with "Tajik reviewed (date)".

    python3 tool/tg_review.py status [--web ../nizom-frontend]
    python3 tool/tg_review.py sync-web --web ../nizom-frontend
    python3 tool/tg_review.py next [--size 15] [--web ../nizom-frontend]
    python3 tool/tg_review.py apply decisions.json

`--web` points at the web repository: a string whose Russian text is word for word on the web
gets the web's Tajik as a suggestion. `sync-web` marks as reviewed the strings whose Tajik is
already exactly the web's (the team checked those there).

`decisions.json` maps a key to its answer: `null` keeps the Tajik as it is ("ok"), a string is the
new Tajik text. Placeholders of the Russian string (`{name}`) must stay in the new text.

The tool edits lines and leaves the rest of the file as it is: a Tajik value is one line, a `@key`
entry of the template is one line or a block of lines. Only the standard library: it runs where Flutter does not.
"""
import argparse
import datetime
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / "lib" / "l10n"
FLAG = re.compile(r"\s*Tajik needs review\.?")


def _load(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def flagged_keys(ru: dict) -> list:
    """Keys whose Tajik waits for review, in the order of the template."""
    return [
        key[1:]
        for key, meta in ru.items()
        if key.startswith("@")
        and not key.startswith("@@")
        and isinstance(meta, dict)
        and FLAG.search(str(meta.get("description", "")))
    ]


def placeholders(ru: dict, key: str) -> list:
    meta = ru.get("@" + key) or {}
    return sorted((meta.get("placeholders") or {}).keys())


def web_texts(web_root: Path) -> dict:
    """Russian text on the web -> the set of its Tajik texts there."""
    found = {}
    ru_dir = web_root / "public" / "locales" / "ru"
    for ru_file in sorted(ru_dir.glob("*.json")):
        tg_file = web_root / "public" / "locales" / "tg" / ru_file.name
        if not tg_file.is_file():
            continue
        try:
            ru_tree, tg_tree = _load(ru_file), _load(tg_file)
        except ValueError:
            continue

        def walk(ru_node, tg_node):
            for name, value in ru_node.items():
                other = tg_node.get(name) if isinstance(tg_node, dict) else None
                if isinstance(value, dict):
                    walk(value, other or {})
                elif isinstance(value, str) and isinstance(other, str):
                    found.setdefault(value.strip(), set()).add(other.strip())

        walk(ru_tree, tg_tree)
    return found


def _mark_reviewed(ru_lines: list, keys: set, note: str) -> int:
    """Replaces the flag in the `@key` entries of these keys; returns how many entries changed.

    An entry is one line (`"@key": {"description": ...},`) or a block over several lines; a block
    ends where the next top-level key (same single-level indent: tab or two spaces) or the closing
    brace of the file starts.
    """
    changed = 0
    for i, line in enumerate(ru_lines):
        match = re.match(r'^(\t|  )"@([^"@]+)":', line)
        if not match or match.group(2) not in keys:
            continue
        indent = match.group(1)
        end = i + 1
        while end < len(ru_lines) and not (
            ru_lines[end].startswith(indent + '"') or ru_lines[end].startswith("}")
        ):
            end += 1
        for j in range(i, end):
            if FLAG.search(ru_lines[j]):
                ru_lines[j] = FLAG.sub(" " + note, ru_lines[j], count=1)
                changed += 1
                break
    return changed


def _set_values(tg_lines: list, values: dict) -> int:
    """Writes new Tajik values into their key lines; returns how many lines changed."""
    changed = 0
    for i, line in enumerate(tg_lines):
        match = re.match(r'^(\s*"([^"@]+)": )(".*")(,?)\s*$', line)
        if match and match.group(2) in values:
            text = json.dumps(values[match.group(2)], ensure_ascii=False)
            tg_lines[i] = f"{match.group(1)}{text}{match.group(4)}\n"
            changed += 1
    return changed


def _read_lines(path: Path) -> list:
    return path.read_text(encoding="utf-8").splitlines(keepends=True)


def _write_lines(path: Path, lines: list) -> None:
    path.write_text("".join(lines), encoding="utf-8")


def today() -> str:
    return datetime.date.today().isoformat()


def cmd_status(args) -> int:
    ru, tg = _load(L10N / "app_ru.arb"), _load(L10N / "app_tg.arb")
    keys = flagged_keys(ru)
    total = sum(1 for key in ru if not key.startswith("@"))
    print(f"Tajik waits for review: {len(keys)} of {total} strings")
    if args.web:
        web = web_texts(Path(args.web))
        same = sum(1 for key in keys if tg.get(key) in web.get(str(ru.get(key)).strip(), ()))
        other = sum(
            1
            for key in keys
            if str(ru.get(key)).strip() in web and tg.get(key) not in web[str(ru.get(key)).strip()]
        )
        print(f"  same as the web (sync-web marks them): {same}")
        print(f"  on the web with another Tajik (shown first): {other}")
    return 0


def cmd_sync_web(args) -> int:
    ru, tg = _load(L10N / "app_ru.arb"), _load(L10N / "app_tg.arb")
    web = web_texts(Path(args.web))
    keys = {
        key
        for key in flagged_keys(ru)
        if tg.get(key) in web.get(str(ru.get(key)).strip(), ())
    }
    lines = _read_lines(L10N / "app_ru.arb")
    changed = _mark_reviewed(lines, keys, f"Tajik as on the web ({today()}).")
    _write_lines(L10N / "app_ru.arb", lines)
    print(f"marked as reviewed (same Tajik as on the web): {changed}")
    return 0


def cmd_next(args) -> int:
    ru, tg = _load(L10N / "app_ru.arb"), _load(L10N / "app_tg.arb")
    web = web_texts(Path(args.web)) if args.web else {}
    keys = flagged_keys(ru)
    # Strings with a web suggestion first: those are the quickest to decide.
    keys.sort(key=lambda key: str(ru.get(key)).strip() not in web)
    batch = keys[: args.size]
    if not batch:
        print("Nothing waits for review.")
        return 0
    for number, key in enumerate(batch, 1):
        print(f"{number}. {key}")
        print(f"   ru: {ru.get(key)}")
        print(f"   tg: {tg.get(key)}")
        suggestions = sorted(web.get(str(ru.get(key)).strip(), set()) - {tg.get(key)})
        if suggestions:
            print(f"   web: {' | '.join(suggestions)}")
    print(f"\n{len(batch)} of {len(keys)} shown")
    return 0


def check_decisions(ru: dict, decisions: dict) -> list:
    """Problems that stop an `apply`: unknown keys, wrong types, lost placeholders."""
    problems = []
    for key, value in decisions.items():
        if key not in ru or key.startswith("@"):
            problems.append(f"{key}: no such key in app_ru.arb")
            continue
        if value is None:
            continue
        if not isinstance(value, str) or not value.strip():
            problems.append(f"{key}: the answer must be null (ok) or a non-empty text")
            continue
        for name in placeholders(ru, key):
            if "{" + name not in value:
                problems.append(f"{key}: the placeholder {{{name}}} is missing in the new text")
    return problems


def cmd_apply(args) -> int:
    ru = _load(L10N / "app_ru.arb")
    try:
        decisions = _load(Path(args.decisions))
    except (OSError, ValueError) as error:
        print(f"cannot read {args.decisions}: {error}", file=sys.stderr)
        return 1
    if not isinstance(decisions, dict):
        print("decisions must be a JSON object {key: null | text}", file=sys.stderr)
        return 1
    problems = check_decisions(ru, decisions)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1

    new_values = {key: value for key, value in decisions.items() if value is not None}
    tg_lines = _read_lines(L10N / "app_tg.arb")
    written = _set_values(tg_lines, new_values)
    ru_lines = _read_lines(L10N / "app_ru.arb")
    marked = _mark_reviewed(ru_lines, set(decisions), f"Tajik reviewed ({today()}).")
    _write_lines(L10N / "app_tg.arb", tg_lines)
    _write_lines(L10N / "app_ru.arb", ru_lines)
    print(f"new Tajik texts: {written}, marked as reviewed: {marked}")
    return 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = parser.add_subparsers(dest="command", required=True)
    status = sub.add_parser("status", help="how many strings wait")
    status.add_argument("--web")
    sync = sub.add_parser("sync-web", help="mark strings whose Tajik is the web's")
    sync.add_argument("--web", required=True)
    nxt = sub.add_parser("next", help="the next batch to review")
    nxt.add_argument("--size", type=int, default=15)
    nxt.add_argument("--web")
    apply = sub.add_parser("apply", help="apply the owner's answers")
    apply.add_argument("decisions")
    args = parser.parse_args(argv)
    return {
        "status": cmd_status,
        "sync-web": cmd_sync_web,
        "next": cmd_next,
        "apply": cmd_apply,
    }[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
