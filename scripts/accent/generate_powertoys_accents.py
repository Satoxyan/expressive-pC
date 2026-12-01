#!/usr/bin/env python3
"""Generate the Quick Accent character table from PowerToys' CharacterMappings.cs.

The data is taken 1:1 from microsoft/PowerToys (MIT):
  src/modules/poweraccent/PowerAccent.Common/CharacterMappings.cs
The default PowerToys setting is `selected_lang = ALL`, so every language is
merged in the same order PowerToys uses: groups first, then DisplayOrder,
duplicates dropped with the first occurrence winning.

Only letters and digits are emitted (the trigger keys this port supports).
"""

import argparse
import json
import re
import urllib.request
from pathlib import Path

SOURCE_URL = (
    "https://raw.githubusercontent.com/microsoft/PowerToys/main/"
    "src/modules/poweraccent/PowerAccent.Common/CharacterMappings.cs"
)
REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = REPO_ROOT / "services/AccentCharacters.js"

GROUPS = ["UserDefined", "Language", "Special"]
ENTRY_RE = re.compile(
    r'new\(Language\.(\w+),\s*"[^"]*",\s*LanguageGroup\.(\w+),')
PAIR_RE = re.compile(r'\[LetterKey\.(VK_\w+)\]\s*=\s*\[([^\]]*)\]')
STRING_RE = re.compile(r'"((?:[^"\\]|\\.)*)"')
ESCAPE_RE = re.compile(r'\\u([0-9a-fA-F]{4})')
KEY_RE = re.compile(r"^VK_([A-Z0-9])$")


def _decode(raw):
    return ESCAPE_RE.sub(lambda m: chr(int(m.group(1), 16)), raw)


def _list_order(source, pattern, name):
    match = re.search(pattern + r".*?\[(.*?)\]\)", source, re.S)
    return re.findall(r"(?:LanguageGroup|Language)\." + name, match.group(1)) if match else []


def build_table(source):
    group_order = _list_order(
        source, r"GroupDisplayOrder = Array\.AsReadOnly<LanguageGroup>\(", r"(\w+)")
    display_order = _list_order(
        source, r"DisplayOrder = Array\.AsReadOnly<Language>\(", r"(\w+)")

    starts = [m.start() for m in ENTRY_RE.finditer(source)]
    blocks = []
    for index, start in enumerate(starts):
        end = starts[index + 1] if index + 1 < len(starts) else len(source)
        block = source[start:end]
        match = ENTRY_RE.match(block)
        if not match:
            continue
        chars = {}
        for key, values in PAIR_RE.findall(block):
            names = KEY_RE.match(key)
            if not names:
                continue
            chars.setdefault(key, []).extend(
                _decode(value) for value in STRING_RE.findall(values))
        blocks.append((match.group(1), match.group(2), chars))

    def sort_key(block):
        language, group, _ = block
        return (
            GROUPS.index(group) if group in GROUPS else len(GROUPS),
            display_order.index(language) if language in display_order else len(display_order),
            language,
        )

    table = {}
    for _language, _group, chars in sorted(blocks, key=sort_key):
        for key, values in chars.items():
            names = KEY_RE.match(key)
            if not names:
                continue
            target = table.setdefault(names.group(1).lower(), [])
            for value in values:
                if value not in target:
                    target.append(value)
    return table


def to_js(table):
    ordered = {key: table[key] for key in
               list("abcdefghijklmnopqrstuvwxyz") + list("0123456789") if key in table}
    body = ",\n".join(
        f'  {json.dumps(key)}: {json.dumps(values, ensure_ascii=False)}'
        for key, values in ordered.items())
    return (
        "// Generated from microsoft/PowerToys (MIT).\n"
        "// Source: src/modules/poweraccent/PowerAccent.Common/CharacterMappings.cs\n"
        "// Do not edit by hand. Regenerate with scripts/accent/generate_powertoys_accents.py\n"
        "var characters = {\n" + body + "\n}\n")


def _read(source):
    if source.startswith("http://") or source.startswith("https://"):
        with urllib.request.urlopen(source) as response:
            return response.read().decode("utf-8")
    return Path(source).read_text(encoding="utf-8")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", default=SOURCE_URL)
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    args = parser.parse_args()
    table = build_table(_read(args.source))
    Path(args.out).write_text(to_js(table), encoding="utf-8")
    print(f"Wrote {len(table)} keys to {args.out}")


if __name__ == "__main__":
    main()
