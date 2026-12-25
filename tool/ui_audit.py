#!/usr/bin/env python3
"""Arayüz ögesi izlenebilirlik denetimi (KB-034).

trace.py gereksinimden teste bakar. Bu betik ters yönü denetler: `app/lib/ui`
altındaki her etkileşimli öge (dokunulan, değiştirilen, yazılan) için

  1. test: ögenin metni (etiket, ipucu, başlık) bir testte bir etkileşim
     çağrısıyla (tap, enterText, drag...) aynı satırda geçer ve bu metin başka
     bir etkileşimli ögede kullanılmaz; ya da ögenin hemen
     üstünde (3 satır) `// test: <test adından parça>` vardır ve o parça bir
     test adında bulunur;
  2. gereksinim: ögenin üstündeki 15 satırda veya içinde bulunduğu sınıfın
     ya da üst düzey işlevin `///` açıklamasında gereksinim kimliği vardır
     (KHV-..., KB-..., UC-...).

Sayfa düzeyi (KB-035): `app.dart`'taki her rota `app/test/ui/pages_test.dart`
sayfa kaydında gereksinimiyle bulunur (orada ortak sayfa denetiminden geçer),
kayıttaki her rota gerçekten vardır ve her ekran sınıfının açıklamasında
gereksinim kimliği vardır.

Kullanım:
  python3 tool/ui_audit.py           # raporu yazar: docs/kalite/sayfa-izlenebilirlik.md
  python3 tool/ui_audit.py --check   # eksik varsa veya rapor eskiyse 1 döner
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UI = ROOT / "app/lib/ui"
TESTS = [ROOT / "app/test", ROOT / "app/integration_test"]
APP = ROOT / "app/lib/app.dart"
PAGES = ROOT / "app/test/ui/pages_test.dart"
REPORT = ROOT / "docs/kalite/sayfa-izlenebilirlik.md"

REQ = re.compile(r"\b(KHV-[A-Z]+(?:-[A-Z]+)?-\d{3}|KB-\d{3}|UC-\d{2})\b")
WIDGET = re.compile(
    r"\b(IconButton(?:\.filled|\.outlined)?|FilledButton(?:\.tonal|\.icon|\.tonalIcon)?"
    r"|TextButton(?:\.icon)?|OutlinedButton(?:\.icon)?|ElevatedButton"
    r"|ChoiceChip|FilterChip|ActionChip|InputChip|SwitchListTile|CheckboxListTile"
    r"|RadioListTile|Switch|Checkbox|ListTile|PopupMenuItem|MenuItemButton"
    r"|SegmentedButton|Slider|FloatingActionButton(?:\.extended)?|HoldButton"
    r"|InkWell|GestureDetector|SearchBar|TextField|TextFormField|DropdownMenu"
    r"|NavigationDestination|DropdownButtonFormField|DropdownButton"
    r"|ExpansionTile|PopupMenuButton|SimpleDialogOption|RawGestureDetector"
    r"|MenuAnchor|TactileButton|TactileIconButton|TactileChoice"
    r"|TactileNavBar|PressScale|HudSwitchTile|HudCheckTile|HudSwitch|HudTile"
    r"|HudExpansion)(?:<[^>(]*>)?\("
)
# Kendi işleyicisi olmadan da etkileşimli olanlar (ör. RadioGroup içindeki
# RadioListTile, açılır kart, menü düğmesi) (KB-036).
ALWAYS = {"HoldButton", "TextField", "TextFormField", "SearchBar",
          "NavigationDestination", "PopupMenuItem", "RadioListTile",
          "ExpansionTile", "PopupMenuButton", "RawGestureDetector",
          "DropdownButtonFormField", "DropdownButton", "HudExpansion"}
HANDLER = re.compile(r"\bon(Pressed|Tap|Changed|Selected|Submitted|LongPress|"
                     r"Confirmed|SelectionChanged|ExpansionChanged)\s*:")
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


def enclosing_class(lines: list[str], ln: int) -> str:
    """Ögeyi içeren sınıf; `State` sınıfı bileşenin adıyla."""
    for i in range(ln - 1, -1, -1):
        m = re.match(r"class (\w+)(?: extends \w*State<(\w+)>)?", lines[i])
        if m:
            return m.group(2) or m.group(1)
        if lines[i] and not lines[i][0].isspace() and not lines[i].startswith(
                ("//", "}", ")", "]", "@")):
            fn = re.match(r"[\w<>?, ]*?(\w+)\(", lines[i])
            return fn.group(1) if fn else ""
    return ""


def routes() -> list[dict]:
    """`app.dart`'taki rotalar: tam yol ve ekran sınıfı."""
    src = APP.read_text(encoding="utf-8")
    out: list[dict] = []
    stack: list[tuple[int, str]] = []
    for m in re.finditer(r"^( *)GoRoute\(", src, re.M):
        indent = len(m.group(1))
        body = body_of(src, m.end())
        path = re.search(r"path:\s*'([^']+)'", body).group(1)
        head = body.split("routes:")[0]
        screen = re.search(r"\b([A-Z]\w*Screen)\(", head)
        while stack and stack[-1][0] >= indent:
            stack.pop()
        if path.startswith("/"):
            full = path
        else:
            parent = stack[-1][1] if stack else ""
            full = parent.rstrip("/") + "/" + path
        stack.append((indent, full))
        out.append({"route": full, "screen": screen.group(1) if screen else ""})
    return out


def page_registry() -> list[dict]:
    src = PAGES.read_text(encoding="utf-8")
    out = []
    for m in re.finditer(r"\(\s*route:\s*'([^']+)',(.*?)\),\n", src, re.S):
        reqs = re.search(r"reqs:\s*((?:'[^']*'\s*)+)", m.group(2))
        title = re.search(r"title:\s*'([^']*)'", m.group(2))
        out.append({
            "route": m.group(1),
            "title": title.group(1) if title else "",
            "reqs": "".join(re.findall(r"'([^']*)'", reqs.group(1))) if reqs else "",
        })
    return out


def screen_docs() -> dict[str, tuple[str, list[str]]]:
    """Ekran sınıfı → (dosya, açıklamasındaki kimlikler)."""
    out = {}
    for f in sorted(UI.rglob("*.dart")):
        lines = f.read_text(encoding="utf-8").split("\n")
        for i, line in enumerate(lines):
            m = re.match(r"class (\w+Screen) extends", line)
            if m:
                out[m.group(1)] = (
                    str(f.relative_to(ROOT)),
                    sorted(set(REQ.findall(_doc_above(lines, i)))),
                )
    return out


# Testte ögeye gerçekten dokunulduğu, yazıldığı veya sürüklendiği satır;
# metnin testte başka amaçla geçmesi yetmez (KB-036).
ACTION = re.compile(
    r"\b(?:tap|longPress|enterText|drag|dragFrom|ensureVisible|tapShown|"
    r"tapRecipe|reveal|scrollUntilVisible|startGesture|timedDrag)\(")


_ARGS_CACHE: dict[int, list[str]] = {}


def _action_args(tests: str) -> list[str]:
    """Testlerdeki her etkileşim çağrısının parantez içi."""
    key = id(tests)
    if key not in _ARGS_CACHE:
        _ARGS_CACHE[key] = [body_of(tests, m.end()) for m in ACTION.finditer(tests)]
    return _ARGS_CACHE[key]


def interacted(tests: str, text: str) -> bool:
    quoted = (f"'{text}'", f'"{text}"')
    return any(q in a for a in _action_args(tests) for q in quoted)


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
            # Kurucu bildirimi (`const HudTile({super.key, ...})`) öge değildir.
            if body.lstrip().startswith("{") and "super.key" in body[:80]:
                continue
            if kind not in ALWAYS and not HANDLER.search(body):
                continue
            ln = src.count("\n", 0, m.start()) + 1
            texts = TEXT.findall(body) or ANY_TEXT.findall(body)
            above = "\n".join(lines[max(0, ln - 16):ln])
            notes = [n.strip() for n in TEST_NOTE.findall(
                "\n".join(lines[max(0, ln - 4):ln]))]
            tested_by = [t for t in texts if interacted(tests, t)]
            bad_notes = [n for n in notes if not any(n in nm for nm in names)]
            reqs = REQ.findall(above + "\n" + body) or \
                REQ.findall(enclosing_doc(lines, ln - 1))
            out.append({
                "where": f"{f.relative_to(ROOT)}:{ln}",
                "owner": enclosing_class(lines, ln - 1),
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


# Durum tutan ama form taslağı gerekmeyen sayfalar ve gerekçesi
# (KHV-HMI-040, KB-036). Yeni ekran buraya ancak gerekçeyle girer.
NO_DRAFT = {
    "GuidedBrewScreen": "aktif demleme kendi kalıcılığıyla sürer (KHV-HMI-023)",
    "HomeScreen": "yalnız görünüm seçimi (kişi, yöntem, arama); form değil",
    "EquipmentScreen": "yalnız rehber süzgeci; form değil",
    "HelpScreen": "yalnız sözlük araması; form değil",
    "ImportRecipeScreen": "kullanıcı girişi yok; bağlantıdan açılır",
    "ScaleScreen": "Bluetooth bağlantı akışı cihaza bağlı; yeniden başlatılır",
    "CommunityScreen": "yalnız görünüm seçimi (herkes/takip, yöntem); form değil",
    "OnboardingScreen": "kurulum yarıda kalırsa baştan açılır; yalnız seçim, yazı yok",
}


def check_drafts() -> list[str]:
    """Durum tutan her sayfa ekranı FormDraft kullanır veya NO_DRAFT'tadır."""
    problems = []
    for r in routes():
        screen = r["screen"]
        for f in UI.rglob("*.dart"):
            src = f.read_text(encoding="utf-8")
            m = re.search(rf"class _\w+ extends ConsumerState<{screen}>([^{{]*)\{{", src)
            if not m:
                continue
            if "FormDraft" not in m.group(1) and screen not in NO_DRAFT:
                problems.append(f"{screen} durum tutuyor ama FormDraft yok "
                                "(KHV-HMI-040); taslak ekleyin veya "
                                "NO_DRAFT'a gerekçeyle yazın")
    return sorted(set(problems))


def check_pages() -> list[str]:
    problems = check_drafts()
    app = routes()
    reg = {p["route"]: p for p in page_registry()}
    docs = screen_docs()
    known = known_ids()
    for r in app:
        if r["route"] not in reg:
            problems.append(f"{r['route']} sayfa kaydında yok "
                            f"({PAGES.relative_to(ROOT)})")
        if not r["screen"]:
            problems.append(f"{r['route']} ekran sınıfı bulunamadı")
        elif not docs.get(r["screen"], ("", []))[1]:
            problems.append(f"{r['route']}: {r['screen']} açıklamasında "
                            "gereksinim kimliği yok")
    for route, p in reg.items():
        if route not in {r["route"] for r in app}:
            problems.append(f"kayıttaki {route} app.dart'ta yok")
        if not REQ.search(p["reqs"]):
            problems.append(f"kayıttaki {route} gereksinimsiz")
    for screen, (_, ids) in docs.items():
        for i in ids:
            if not i.startswith("UC-") and i not in known:
                problems.append(f"{screen}: bilinmeyen kimlik {i}")
    return problems


def render_report(items: list[dict]) -> str:
    """Sayfa ve öge izlenebilirlik raporu (yazdırılabilir)."""
    app = routes()
    reg = {p["route"]: p for p in page_registry()}
    docs = screen_docs()
    screens = {r["screen"] for r in app}
    by_owner: dict[str, list[dict]] = {}
    for i in items:
        by_owner.setdefault(i["owner"], []).append(i)
    out = [
        "# Sayfa ve öge izlenebilirliği",
        "",
        "Bu dosya `python3 tool/ui_audit.py` ile üretilir; elle düzenlemeyin. "
        "CI güncel olmayan raporu reddeder (KB-034, KB-035).",
        "",
        "Her sayfa `app/test/ui/pages_test.dart` kaydındaki ortak denetimden "
        "geçer: açılır ve başlığı görünür; 375 pt genişlikte ve en büyük yazı "
        "boyutunda taşmaz; sabit ögeler güvenli alanda; dokunulan her öge "
        "etiketli ve en az 48 dp; çekmece menü yok; geçiş en fazla 400 ms "
        "(KHV-HMI-025..029, HMI-031, KHV-NFR-008). Testin adı: "
        "`sayfa <rota>: ...`.",
        "",
        "## Sayfalar",
        "",
        "| Rota | Ekran | Sayfanın gereksinimi (kayıt) | Ekran sınıfı açıklaması | "
        "Ekrandaki etkileşimli öge (testli / toplam) |",
        "| --- | --- | --- | --- | ---: |",
    ]
    for r in app:
        file, ids = docs.get(r["screen"], ("", []))
        own = by_owner.get(r["screen"], [])
        tested = sum(i["tested"] for i in own)
        out.append(
            f"| `{r['route']}` | {r['screen']} (`{file.replace('app/lib/ui/', '')}`) | "
            f"{reg.get(r['route'], {}).get('reqs', '**kayıtsız**')} | "
            f"{', '.join(ids) or '**yok**'} | {tested} / {len(own)} |")
    out += [
        "",
        "## Ögeler",
        "",
        "Sınıf: ögenin içinde bulunduğu ekran veya ortak bileşen. Test: ögenin "
        "metniyle geçtiği test ya da ögenin üstündeki `// test:` notu.",
        "",
        "| Sınıf | Konum | Öge | Metin | Test | Gereksinim |",
        "| --- | --- | --- | --- | --- | --- |",
    ]
    order = sorted(by_owner, key=lambda o: (o not in screens, o))
    for owner in order:
        for i in by_owner[owner]:
            test = "; ".join(i["notes"]) if i["notes"] else (
                "metin testte: " + ", ".join(i["tested_by"]) if i["tested"]
                else "**yok**")
            text = i["text"].replace("|", "\\|")
            out.append(
                f"| {owner} | `{i['where'].replace('app/lib/ui/', '')}` | "
                f"{i['kind']} | {text} | {test} | {', '.join(i['reqs'])} |")
    return "\n".join(out) + "\n"


def main(argv: list[str]) -> int:
    items = scan()
    known = known_ids()
    no_test = [i for i in items if not i["tested"]]
    no_req = [i for i in items if not i["reqs"]]
    unknown = sorted({(i["where"], r) for i in items for r in i["reqs"]
                      if not r.startswith("UC-") and r not in known})
    for i in no_test:
        extra = f" (testte bulunmayan not: {i['bad_notes']})" if i["bad_notes"] else ""
        print(f"TESTSİZ: {i['where']} {i['kind']} '{i['text']}'{extra}")
    for i in no_req:
        print(f"GEREKSİNİMSİZ: {i['where']} {i['kind']} '{i['text']}'")
    for where, r in unknown:
        print(f"BİLİNMEYEN KİMLİK: {where} {r}")
    page_problems = check_pages()
    for p in page_problems:
        print(f"SAYFA: {p}")
    report = render_report(items)
    stale = REPORT.exists() is False or REPORT.read_text(encoding="utf-8") != report
    if "--check" not in argv:
        REPORT.write_text(report, encoding="utf-8")
        print(f"yazıldı: {REPORT.relative_to(ROOT)}")
    elif stale:
        print("RAPOR ESKİ: python3 tool/ui_audit.py çalıştırıp "
              f"{REPORT.relative_to(ROOT)} dosyasını commit'leyin")
    print(f"Etkileşimli öge: {len(items)}, testsiz: {len(no_test)}, "
          f"gereksinimsiz: {len(no_req)}, bilinmeyen kimlik: {len(unknown)}; "
          f"sayfa: {len(routes())}, sayfa sorunu: {len(page_problems)}")
    failed = no_test or no_req or unknown or page_problems or stale
    return 1 if "--check" in argv and failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
