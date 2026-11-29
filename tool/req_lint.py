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
                   re.UNICODE)
VAGUE = ["kolay", "hızlı", "uygun", "kullanıcı dostu", "gerekirse",
         "mümkün olduğunca", "yeterli", "makul", "esnek", "vb.", "vs.",
         "gibi şeyler", "ve benzeri", "olabildiğince"]
METHOD = re.compile(r"^(?:T|G|İ|A)(?:\+(?:T|G|İ|A))*$")
# Cümle sonu: nokta + boşluk + büyük harf; parantez ve sayı içindeki
# noktalar (KHV-FR-ENG-008, 1.600) sayılmaz.
SENTENCE_END = re.compile(r"[.!?]\s+[A-ZÇĞİÖŞÜ\"]")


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
        modals = MODAL.findall(text)
        if len(modals) != 1:
            problems.append(
                f"{where} {len(modals)} yükümlülük kipi var, 1 olmalı (A2): "
                f"{', '.join(modals) or '-'}")
        low = text.lower()
        for v in VAGUE:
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


def main(argv: list[str]) -> int:
    rows = load(CATALOG)
    matrix_ids = {r["gereksinim"] for r in load(MATRIX)}
    problems = lint(rows, matrix_ids)
    for p in problems:
        print(p)
    parents = {r["ust"] for r in rows if r["ust"]}
    print(f"Atomik gereksinim: {len(rows)} (bileşikten ayrılan üst madde: "
          f"{len(parents)}); sorun: {len(problems)}")
    return 1 if problems and "--check" in argv else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
