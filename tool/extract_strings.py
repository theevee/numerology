#!/usr/bin/env python3
"""Lists user-facing English string literals in the app as translation keys.

Adjacent literals ('a' 'b') are joined, and ${...} / $name interpolations
become {} placeholders, which is how lib/nimit/l10n/l10n.dart matches them.
Writes tool/strings_en.json: {"key": ["file:line", ...]}.
"""
import glob
import json
import re
import sys

ROOTS = [
    'lib/nimit/**/*.dart',
    'lib/views/cycles_tab.dart',
    'lib/views/grid_tab.dart',
    'lib/views/karmic_tab.dart',
    'lib/views/overview_tab.dart',
    'lib/constants/numerology_interpretations.dart',
    'lib/services/numerology_calculator.dart',
    'lib/models/numerology_models.dart',
]
SKIP_FILES = ('/l10n/',)


def scan_string(src, i):
    """Parses one Dart string literal at src[i]; returns (parts, end) where
    parts is a list of literal text and None for each interpolation."""
    raw = False
    if src[i] == 'r':
        raw = True
        i += 1
    q = src[i]
    triple = src[i:i + 3] == q * 3
    i += 3 if triple else 1
    parts, buf = [], []
    while i < len(src):
        if triple and src[i:i + 3] == q * 3:
            parts.append(''.join(buf))
            return parts, i + 3
        if not triple and src[i] == q:
            parts.append(''.join(buf))
            return parts, i + 1
        c = src[i]
        if c == '\\' and not raw:
            nxt = src[i + 1]
            if nxt == 'u':
                if src[i + 2] == '{':
                    end = src.index('}', i)
                    buf.append(chr(int(src[i + 3:end], 16)))
                    i = end + 1
                else:
                    buf.append(chr(int(src[i + 2:i + 6], 16)))
                    i += 6
                continue
            buf.append({'n': '\n', 't': '\t'}.get(nxt, nxt))
            i += 2
            continue
        if c == '$' and not raw:
            if src[i + 1] == '{':
                parts.append(''.join(buf))
                buf = []
                parts.append(None)
                i = skip_braces(src, i + 1)
                continue
            m = re.match(r'[A-Za-z_][A-Za-z0-9_]*', src[i + 1:])
            if m:
                parts.append(''.join(buf))
                buf = []
                parts.append(None)
                i += 1 + m.end()
                continue
        buf.append(c)
        i += 1
    raise ValueError('unterminated string')


def skip_braces(src, i):
    """src[i] == '{'; returns index after the matching '}' (strings aware)."""
    depth = 0
    while i < len(src):
        c = src[i]
        if c in '\'"' or (c == 'r' and i + 1 < len(src) and src[i + 1] in '\'"'
                          and not src[i - 1].isalnum()):
            _, i = scan_string(src, i)
            continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    return i


def literals(src):
    """Yields (offset, template) for every top-level string, joining
    adjacent literals."""
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if src.startswith('//', i):
            i = src.find('\n', i)
            if i < 0:
                return
            continue
        if src.startswith('/*', i):
            i = src.find('*/', i) + 2
            continue
        is_raw = c == 'r' and i + 1 < n and src[i + 1] in '\'"' and not (
            i > 0 and (src[i - 1].isalnum() or src[i - 1] == '_'))
        if c in '\'"' or is_raw:
            start = i
            pieces = []
            while True:
                parts, i = scan_string(src, i)
                pieces.extend(parts)
                j = i
                while j < n and src[j] in ' \t\r\n':
                    j += 1
                if j < n and (src[j] in '\'"' or (src[j] == 'r' and j + 1 < n
                                                  and src[j + 1] in '\'"')):
                    i = j
                    continue
                break
            text = ''.join('{}' if p is None else p for p in pieces)
            yield start, text, src[max(0, start - 60):start]
            continue
        i += 1


def is_user_text(t, before):
    if not re.search(r'[A-Za-z]{2}', t):
        return False
    if re.search(r'(import|export|part)\s*$', before):
        return False
    if t.startswith(('package:', 'assets/', 'dart:', 'http')):
        return False
    if re.fullmatch(r'[a-z_][A-Za-z0-9_]*', t):  # identifiers / keys
        return False
    if re.fullmatch(r'[yMdEHhmsaLkKz\'., :/-]+', t):  # DateFormat patterns
        return False
    if re.search(r'(getSetting|setSetting|ValueKey|Key)\(\s*$', before):
        return False
    if re.search(r'DateFormat\(\s*$', before):
        return False
    if re.search(r'(SELECT|INSERT|UPDATE|CREATE|DELETE FROM)\b', t):
        return False
    return True


def main():
    out = {}
    files = sorted({f for r in ROOTS for f in glob.glob(r, recursive=True)})
    for f in files:
        if any(s in f for s in SKIP_FILES):
            continue
        src = open(f, encoding='utf-8').read()
        for off, text, before in literals(src):
            if not is_user_text(text, before):
                continue
            line = src.count('\n', 0, off) + 1
            out.setdefault(text, []).append(f'{f}:{line}')
    json.dump(out, open('tool/strings_en.json', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)
    words = sum(len(k.split()) for k in out)
    print(f'{len(out)} keys, {words} words', file=sys.stderr)


if __name__ == '__main__':
    main()
