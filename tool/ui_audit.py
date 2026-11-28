#!/usr/bin/env python3
"""Arayüz ögesi izlenebilirlik denetimi (KB-034).

trace.py gereksinimden teste bakar. Bu betik ters yönü denetler: `app/lib/ui`
altındaki her etkileşimli öge (dokunulan, değiştirilen, yazılan) için

  1. test: ögenin metni (etiket, ipucu, başlık) bir testte tırnak içinde geçer
     ve bu metin başka bir etkileşimli ögede kullanılmaz; ya da ögenin hemen
     üstünde (3 satır) `// test: <test adından parça>` vardır ve o parça bir
     test adında bulunur;
  2. gereksinim: ögenin üstündeki 15 satırda veya içinde bulunduğu sınıfın
     ya da üst düzey işlevin `///` açıklamasında gereksinim kimliği vardır
     (KHV-..., KB-..., UC-...).

Kullanım:
  python3 tool/ui_audit.py           # tüm ögeleri listeler
  python3 tool/ui_audit.py --check   # eksik varsa 1 döner
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UI = ROOT / "app/lib/ui"
TESTS = [ROOT / "app/test", ROOT / "app/integration_test"]

REQ = re.compile(r"\b(KHV-[A-Z]+(?:-[A-Z]+)?-\d{3}|KB-\d{3}|UC-\d{2})\b")
WIDGET = re.compile(
    r"\b(IconButton(?:\.filled|\.outlined)?|FilledButton(?:\.tonal|\.icon|\.tonalIcon)?"
    r"|TextButton(?:\.icon)?|OutlinedButton(?:\.icon)?|ElevatedButton"
    r"|ChoiceChip|FilterChip|ActionChip|InputChip|SwitchListTile|CheckboxListTile"
    r"|RadioListTile|Switch|Checkbox|ListTile|PopupMenuItem|MenuItemButton"
    r"|SegmentedButton|Slider|FloatingActionButton(?:\.extended)?|HoldButton"
    r"|InkWell|GestureDetector|SearchBar|TextField|TextFormField|DropdownMenu"
    r"|NavigationDestination)\("
)
ALWAYS = {"HoldButton", "TextField", "TextFormField", "SearchBar",
          "NavigationDestination", "PopupMenuItem"}
HANDLER = re.compile(r"\bon(Pressed|Tap|Changed|Selected|Submitted|LongPress|"
                     r"Confirmed)\s*:")
TEXT = re.compile(
    r"(?:tooltip|label|hintText|labelText|helperText|title|child|semanticLabel)"
    r"\s*:\s*(?:const\s+)?(?:Text\(\s*)?'([^'$\n]{2,})'"
)
ANY_TEXT = re.compile(r"Text\(\s*'([^'$\n]{2,})'")
TEST_NOTE = re.compile(r"//\s*test:\s*(.+)$", re.M)
TEST_NAME = re.compile(r"testWidgets\(\s*((?:'[^']*'\s*)+)", re.S)


def body_of(src: str, start: int) -> str:
    depth, i = 1, start
    while depth and i < len(src):
        c = src[i]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        i += 1
    return src[start:i]


def _doc_above(lines: list[str], i: int) -> str:
    j, doc = i - 1, []
    while j >= 0 and (lines[j].startswith("///") or lines[j].startswith("@")):
        doc.append(lines[j])
        j -= 1
    return "\n".join(doc)


def enclosing_doc(lines: list[str], ln: int) -> str:
    """Ögeyi içeren üst düzey bildirimin `///` açıklaması; `State` sınıfında
    bileşenin (widget) açıklaması da eklenir."""
    for i in range(ln - 1, -1, -1):
        line = lines[i]
        if line and not line[0].isspace() and not line.startswith(
                ("//", "}", ")", "]")):
            doc = _doc_above(lines, i)
            m = re.match(r"class \w+ extends \w*State<(\w+)>", line)
            if m:
                for k, other in enumerate(lines):
                    if re.match(rf"class {m.group(1)}\b", other):
                        doc += "\n" + _doc_above(lines, k)
            return doc
    return ""


def load_tests() -> tuple[str, list[str]]:
    srcs = [p.read_text(encoding="utf-8") for d in TESTS for p in d.rglob("*.dart")]
    all_src = "\n".join(srcs)
    names = []
    for m in TEST_NAME.finditer(all_src):
        names.append("".join(re.findall(r"'([^']*)'", m.group(1))))
    return all_src, names


def scan() -> list[dict]:
    tests, names = load_tests()
    out = []
    for f in sorted(UI.rglob("*.dart")):
        src = f.read_text(encoding="utf-8")
        lines = src.split("\n")
        for m in WIDGET.finditer(src):
            kind = m.group(1)
            # `Switch(` tek başına; SwitchListTile ayrı yakalanır.
            body = body_of(src, m.end())
            if kind not in ALWAYS and not HANDLER.search(body):
                continue
            ln = src.count("\n", 0, m.start()) + 1
            texts = TEXT.findall(body) or ANY_TEXT.findall(body)
            above = "\n".join(lines[max(0, ln - 16):ln])
            notes = [n.strip() for n in TEST_NOTE.findall(
                "\n".join(lines[max(0, ln - 4):ln]))]
            tested_by = [t for t in texts
                         if f"'{t}'" in tests or f'"{t}"' in tests]
            bad_notes = [n for n in notes if not any(n in nm for nm in names)]
            reqs = REQ.findall(above + "\n" + body) or \
                REQ.findall(enclosing_doc(lines, ln - 1))
            out.append({
                "where": f"{f.relative_to(ROOT)}:{ln}",
                "kind": kind,
                "text": texts[0] if texts else "",
                "tested_by": tested_by,
                "notes": notes,
                "bad_notes": bad_notes,
                "reqs": sorted(set(reqs)),
            })
    # Birden çok ögede geçen ad ("Kaydet", "Vazgeç") testte geçti diye
    # hepsi sınanmış sayılmaz; böyle ögede `// test:` notu gerekir.
    from collections import Counter
    shared = Counter(i["text"] for i in out if i["text"])
    for i in out:
        unique = bool(i["text"]) and shared[i["text"]] == 1
        by_text = unique and bool(i["tested_by"])
        i["tested"] = by_text or (bool(i["notes"]) and not i["bad_notes"])
    return out


def known_ids() -> set[str]:
    ids = {line.split(",")[0] for line in
           (ROOT / "docs/kalite/matris.csv").read_text(encoding="utf-8").splitlines()}
    ids |= set(re.findall(r"^\| (KB-\d{3}) ", (ROOT / "docs/kalite/bulgular.md")
                          .read_text(encoding="utf-8"), re.M))
    return ids


def main(argv: list[str]) -> int:
    items = scan()
    known = known_ids()
    no_test = [i for i in items if not i["tested"]]
    no_req = [i for i in items if not i["reqs"]]
    unknown = sorted({(i["where"], r) for i in items for r in i["reqs"]
                      if not r.startswith("UC-") and r not in known})
    if "--check" not in argv:
        for i in items:
            mark = ("T" if i["tested"] else "-") + ("G" if i["reqs"] else "-")
            print(f"{mark} {i['where']} {i['kind']} '{i['text']}' "
                  f"{','.join(i['reqs'])}")
    for i in no_test:
        extra = f" (testte bulunmayan not: {i['bad_notes']})" if i["bad_notes"] else ""
        print(f"TESTSİZ: {i['where']} {i['kind']} '{i['text']}'{extra}")
    for i in no_req:
        print(f"GEREKSİNİMSİZ: {i['where']} {i['kind']} '{i['text']}'")
    for where, r in unknown:
        print(f"BİLİNMEYEN KİMLİK: {where} {r}")
    print(f"Etkileşimli öge: {len(items)}, testsiz: {len(no_test)}, "
          f"gereksinimsiz: {len(no_req)}, bilinmeyen kimlik: {len(unknown)}")
    return 1 if "--check" in argv and (no_test or no_req or unknown) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
