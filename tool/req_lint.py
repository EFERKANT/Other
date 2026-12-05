#!/usr/bin/env python3
"""Gereksinim kataloğunun atomikliğini denetler.

Çalıştırma: python3 tool/req_lint.py [--check]
Girdi: docs/kalite/gereksinimler.csv (kimlik, ust, gereksinim, oncelik,
dogrulama) ve docs/kalite/matris.csv.

Kurallar (gereksinim dokümanı "Atomiklik kuralları"):
  A1  Tek cümle: gereksinim bir cümledir.
  A2  Tek yükümlülük: tam olarak bir "-malı/-meli" kipi vardır.
  A3  Ölçülebilir: belirsiz sözcük (kolay, hızlı, uygun, vb.) yoktur.
  A4  Doğrulama yöntemi T, G, İ, A veya bunların "+" ile birleşimidir.
  A5  Kimlik tekildir; alt kimliğin (ör. KHV-FR-EVT-004.2) üst kimliği
      matristedir.
  A6  Her kimlik (alt kimlikse üstü) izlenebilirlik matrisindedir.
  A7  Matristeki her gereksinim katalogda ya kendisi ya da alt maddeleriyle
      yer alır (açıkta gereksinim kalmaz).
"""
from __future__ import annotations

import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "docs/kalite/gereksinimler.csv"
MATRIX = ROOT / "docs/kalite/matris.csv"

ID = re.compile(r"^KHV-(?:FR-)?[A-Z]{3}-\d{3}(?:\.\d+)?$")
# -malı, -meli, -malıdır, -melidir, -mamalı(dır), -memeli(dir); ünlü
# uyumuyla ve olumsuz biçimleriyle. "olmalıdır" da bir kiptir.
MODAL = re.compile(r"\w+(?:m[ae]l[ıi]|mam[ae]l[ıi]|mem[ae]l[ıi])(?:d[ıi]r)?\b",
                   re.UNICODE | re.IGNORECASE)
# "-malı/-meli" ile biten ama kip olmayan adlar.
NOT_MODAL = {"anomali", "temeli", "optimali", "normali", "kemali", "cemali",
             "emali"}
# Kip dışı yükümlülük biçimleri: tek yükümlülük kuralını atlatır (A2).
OTHER_OBLIGATION = re.compile(
    r"\b\w+(?:mas[ıi] gerek\w*|mak zorunda\w*|mek zorunda\w*|"
    r"(?:acak|ecek)t[ıi]r|m[ae]l[ıi]y[ıi]z)\b", re.IGNORECASE)
# "En fazla N ... -abilmelidir": sınır, yetenek gibi yazılmış (A3).
# Yalnız "ekle/yayımla/gönder/içer/yükle/oluştur" gibi nicelik kotası
# fiilleri; "en fazla 3 ekranda başlatabilmelidir" gibi hedefler değil.
LIMIT_AS_ABILITY = re.compile(
    r"en fazla \d+[^.]*\b(?:ekle|yay[ıi]mla|g[öo]nder|i[çc]er|y[üu]kle|"
    r"olu[şs]tur)\w*[ae]bilmel", re.IGNORECASE)
VAGUE = ["kolay", "hızlı", "uygun", "kullanıcı dostu", "gerekirse",
         "mümkün olduğunca", "yeterli", "makul", "esnek", "vb.", "vs.",
         "gibi şeyler", "ve benzeri", "olabildiğince"]
METHOD = re.compile(r"^(?:T|G|İ|A)(?:\+(?:T|G|İ|A))*$")
# Cümle sonu: nokta + boşluk + büyük harf; parantez ve sayı içindeki
# noktalar (KHV-FR-ENG-008, 1.600) sayılmaz.
SENTENCE_END = re.compile(r"(?<!\bbkz)(?<!\bör)(?<!\bvb)[.!?]\s+[A-ZÇĞİÖŞÜ\"0-9a-zçğıöşü]")


def load(path: Path) -> list[dict[str, str]]:
    with path.open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def lint(rows: list[dict[str, str]], matrix_ids: set[str]) -> list[str]:
    problems: list[str] = []
    seen: set[str] = set()
    for r in rows:
        rid, text = r["kimlik"], r["gereksinim"].strip()
        where = f"{rid}:"
        if not ID.match(rid):
            problems.append(f"{where} kimlik biçimi geçersiz")
        if rid in seen:
            problems.append(f"{where} kimlik yineleniyor (A5)")
        seen.add(rid)
        if SENTENCE_END.search(text):
            problems.append(f"{where} birden fazla cümle (A1)")
        modals = [m for m in MODAL.findall(text)
                  if m.lower() not in NOT_MODAL]
        for o in OTHER_OBLIGATION.findall(text):
            problems.append(f"{where} kip dışı yükümlülük '{o}'; "
                            "-malı/-meli ile yazın (A2)")
        if LIMIT_AS_ABILITY.search(text):
            problems.append(f"{where} sınır yetenek gibi yazılmış; aşan "
                            "işlemin reddini yazın (A3)")
        if len(modals) != 1:
            problems.append(
                f"{where} {len(modals)} yükümlülük kipi var, 1 olmalı (A2): "
                f"{', '.join(modals) or '-'}")
        low = text.lower()
        for v in VAGUE:
            # "X'e uygun" (bir şeye uygunluk) ölçülebilir; tek başına "uygun"
            # değildir.
            if v == "uygun" and re.search(
                    r"\w(?:na|ne|ya|ye|['’]\w*[ae]) uygun\b", low):
                continue
            if re.search(rf"(?<!\w){re.escape(v)}(?!\w)", low):
                problems.append(f"{where} belirsiz ifade '{v}' (A3)")
        if not METHOD.match(r["dogrulama"].strip()):
            problems.append(f"{where} doğrulama yöntemi geçersiz (A4)")
        parent = r["ust"].strip()
        if parent and not rid.startswith(parent + "."):
            problems.append(f"{where} üst kimlik '{parent}' ile uyumsuz (A5)")
        base = parent or rid
        if base not in matrix_ids:
            problems.append(f"{where} {base} izlenebilirlik matrisinde yok (A6)")
    return problems


SELF_TEST = [
    ("Anomali tespit edilmelidir.", 0),
    ("Rapor gönderilecektir.", 2),
    ("Uygulama X'i yapılması gerekir.", 2),
    ("Sistem kayıt TUTMALIDIR.", 0),
    ("Kaydı silmelidir (bkz. Bölüm 3).", 0),
    ("Kaydı silmelidir. 3 saniye beklemelidir.", 2),
    ("Kullanıcı en fazla 4 fotoğraf ekleyebilmelidir.", 1),
    ("Kullanıcı kaydı silebilmeli ve düzenleyebilmelidir.", 1),
]


def self_test() -> list[str]:
    """Denetleyicinin kendi örnekleri: beklenen sorun sayısı."""
    bad = []
    for text, want in SELF_TEST:
        got = len(lint([{"kimlik": "KHV-FR-ONB-001", "ust": "",
                          "gereksinim": text, "oncelik": "", "dogrulama": "T"}],
                       {"KHV-FR-ONB-001"}))
        if got != want:
            bad.append(f"öz-sınama: '{text}' {got} sorun verdi, {want} beklendi")
    return bad


def main(argv: list[str]) -> int:
    rows = load(CATALOG)
    matrix_ids = {r["gereksinim"] for r in load(MATRIX)}
    problems = self_test() + lint(rows, matrix_ids)
    covered = {r["ust"] or r["kimlik"] for r in rows}
    for rid in sorted(matrix_ids - covered):
        problems.append(f"{rid}: katalogda yok (A7)")
    for p in problems:
        print(p)
    parents = {r["ust"] for r in rows if r["ust"]}
    print(f"Atomik gereksinim: {len(rows)} (bileşikten ayrılan üst madde: "
          f"{len(parents)}); sorun: {len(problems)}")
    return 1 if problems and "--check" in argv else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
