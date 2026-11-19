#!/usr/bin/env python3
"""Exports or imports the Khmer translations as a spreadsheet (CSV).

  python3 tool/km_csv.py export   -> store/khmer_translations.csv
  python3 tool/km_csv.py import   <- store/khmer_translations.csv
  (then run: python3 tool/build_km.py)

Columns: English, Khmer, Where (the app file it appears in), Source (which
tool/km/*.json file holds it). Edit only the Khmer column. {} and {name}
are where the app inserts a value: keep the same number of them.
"""
import csv
import glob
import json
import os
import re
import sys

CSV = 'store/khmer_translations.csv'


def load_sources():
    rows = {}
    for f in sorted(glob.glob('tool/km/*.json')):
        for en, km in json.load(open(f, encoding='utf-8')).items():
            rows[en] = (km, f)
    return rows


def export():
    rows = load_sources()
    where = {}
    if os.path.exists('tool/strings_en.json'):
        for en, locs in json.load(open('tool/strings_en.json')).items():
            where[en] = locs[0].split(':')[0].split('/')[-1]
    with open(CSV, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f)
        w.writerow(['English', 'Khmer', 'Where', 'Source'])
        for en, (km, src) in sorted(rows.items(), key=lambda r: r[1][1]):
            w.writerow([en, km, where.get(en, ''), os.path.basename(src)])
    print(f'Wrote {len(rows)} rows to {CSV}')


def placeholders(s):
    return sorted(re.findall(r'\{[a-z0-9]*\}', s))


def import_():
    rows = load_sources()
    changed, problems = {}, []
    with open(CSV, encoding='utf-8-sig', newline='') as f:
        for r in csv.DictReader(f):
            en, km = r['English'], r['Khmer'].strip()
            if en not in rows or not km or km == rows[en][0]:
                continue
            if len(placeholders(km)) != len(placeholders(en)) and not re.search(
                    r'\{\d+\}', km):
                problems.append(en)
                continue
            changed.setdefault(rows[en][1], {})[en] = km
    for src, edits in changed.items():
        data = json.load(open(src, encoding='utf-8'))
        data.update(edits)
        json.dump(data, open(src, 'w', encoding='utf-8'), ensure_ascii=False,
                  indent=0)
    n = sum(len(e) for e in changed.values())
    print(f'Updated {n} translations.')
    for p in problems:
        print(f'  Skipped (placeholder count differs): {p[:70]}')
    print('Now run: python3 tool/build_km.py')


if __name__ == '__main__':
    {'export': export, 'import': import_}[sys.argv[1]]()
