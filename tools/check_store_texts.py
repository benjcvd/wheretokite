#!/usr/bin/env python3
"""Check the ready-to-paste App Store texts in docs/APP_STORE_CONNECT.md.

Reads the "## Version X: paste this" section, one "### <language>" block each, and checks
Apple's limits and our own rules (WHE-560):
- name and subtitle <= 30 characters, keywords <= 100, promotional text <= 170,
  description and What's New <= 4,000;
- keywords: commas without spaces, no duplicate, no word already in the name or subtitle
  (Apple indexes them together, a repeat wastes characters);
- promotional text and description say "1,000" (any separator); no text limits us to Europe and Morocco (the
  list is worldwide: Ben, 23 Dec 2026);
- no double full stop, no stray non-Latin letters, no competitor names, no Pro / paywall.

Prints one line per language and exits 1 on any problem.
"""
import re
import sys
import unicodedata
from pathlib import Path

DOC = Path(__file__).resolve().parent.parent / "docs" / "APP_STORE_CONNECT.md"
LIMITS = {"Name": 30, "Subtitle": 30, "Keywords": 100, "Promotional text": 170,
          "Description": 4000, "What's New": 4000}
EUROPE = ("europe", "europa")
MOROCCO = ("morocco", "marruecos", "maroc", "marrocos", "marokko")
COMPETITORS = ("windy", "windguru", "windfinder", "wisuki", "surfr")
WORD = re.compile(r"[^\W_]+", re.UNICODE)


def words(text: str) -> set[str]:
    return {w.lower() for w in WORD.findall(text)}


def section(doc: str) -> str:
    m = re.search(r"^## Version [^\n]*paste this\n(.*?)(?=^## )", doc, re.M | re.S)
    if not m:
        sys.exit("no '## Version …: paste this' section in " + str(DOC))
    return m.group(1)


def languages(sec: str):
    for block in re.split(r"^### ", sec, flags=re.M)[1:]:
        title, _, body = block.partition("\n")
        fields = dict(re.findall(r"^\| (Name|Subtitle|Keywords) \| `([^`]*)` \|$", body, re.M))
        if not fields:
            continue  # steps, optional lines
        for label in ("Promotional text", "Description", "What's New"):
            m = re.search(r"^\*\*" + re.escape(label) + r"\*\*\n\n```\n(.*?)\n```", body, re.M | re.S)
            if m:
                fields[label] = m.group(1)
        yield title.strip(), fields


def problems(fields: dict[str, str]) -> list[str]:
    out = []
    for label, limit in LIMITS.items():
        text = fields.get(label)
        if text is None:
            out.append(f"{label} missing")
        elif len(text) > limit:
            out.append(f"{label} {len(text)} > {limit}")
    kw = fields.get("Keywords", "")
    items = kw.split(",")
    if any(i != i.strip() or not i for i in items):
        out.append("keywords: space around a comma or empty item")
    taken = words(fields.get("Name", "")) | words(fields.get("Subtitle", ""))
    seen: set[str] = set()
    for w in [w.lower() for i in items for w in WORD.findall(i)]:
        if w in taken:
            out.append(f"keyword '{w}' repeats the name or subtitle")
        if w in seen:
            out.append(f"keyword '{w}' twice")
        seen.add(w)
    for label in ("Promotional text", "Description"):
        low = fields.get(label, "").lower()
        if not re.search(r"1[,.\s\u00a0\u202f]?000", low):
            out.append(f"{label}: no '1,000'")
    for label, text in fields.items():
        if re.search(r"(?<!\.)\.\.(?!\.)", text):
            out.append(f"{label}: double full stop")
        for ch in set(text):
            if ch.isalpha() and not unicodedata.name(ch, "").startswith("LATIN"):
                out.append(f"{label}: non-Latin letter {ch!r} ({unicodedata.name(ch, '?')})")
        low = text.lower()
        if words(text) & set(EUROPE + MOROCCO):
            out.append(f"{label}: names Europe or Morocco (coverage is worldwide)")
        for c in COMPETITORS:
            if re.search(r"\b" + c + r"\b", low):
                out.append(f"{label}: names a competitor ({c})")
        if label != "Subtitle" and (re.search(r"\bPro\b", text) or "paywall" in low or "subscription" in low):
            out.append(f"{label}: mentions Pro or a paywall (v1 is free only)")
    return out


def main() -> int:
    doc = DOC.read_text(encoding="utf-8")
    bad = 0
    langs = list(languages(section(doc)))
    for title, fields in langs:
        p = problems(fields)
        sizes = " ".join(f"{k.split()[0].lower()}={len(fields[k])}" for k in LIMITS if k in fields)
        print(f"{'PROBLEM' if p else 'ok':7} {title}: {sizes}")
        for line in p:
            print(f"        - {line}")
        bad += bool(p)
    if not langs:
        print("PROBLEM no language block found")
        return 1
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
