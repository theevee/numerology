import 'package:intl/intl.dart';
import 'km.dart';

/// App-wide translation. English text is the key; Khmer comes from [kmStrings].
///
/// Text widgets translate themselves (see text.dart), so most code just uses
/// English. Text built from values, like '$name day · $relation', is matched
/// against templates in [kmStrings] whose `{}` placeholders stand for those
/// values; each value is translated in turn.
class L10n {
  L10n._();

  static String _lang = 'en';
  static String get lang => _lang;
  static bool get isKhmer => _lang == 'km';

  static void setLanguage(String code) {
    _lang = code;
    Intl.defaultLocale = code == 'km' ? 'km' : 'en';
    _cache.clear();
  }

  static final Map<String, String> _cache = {};

  static final Map<String, String> _lowerKeys = {
    for (final e in kmStrings.entries) e.key.toLowerCase(): e.value,
  };

  static final List<_Template> _templates = () {
    final list = <_Template>[];
    kmStrings.forEach((en, km) {
      if (!en.contains('{}')) return;
      // Need some fixed text to anchor on; '{} {}' alone matches anything.
      final fixed = en
          .replaceAll('{}', '')
          .replaceAll(RegExp(r'[\s·,:()]'), '');
      if (fixed.isEmpty) return;
      // A placeholder glued to a letter or digit ('{}th', 'No.{}') stands
      // for one word, so '{}th' can't swallow a whole phrase ending in
      // "Perth".
      final parts = en.split('{}');
      final buf = StringBuffer('^${RegExp.escape(parts.first)}');
      final glued = RegExp(r'[\p{L}\p{N}]', unicode: true);
      for (var i = 1; i < parts.length; i++) {
        final before = parts[i - 1];
        final after = parts[i];
        final tight =
            (before.isNotEmpty && glued.hasMatch(before[before.length - 1])) ||
            (after.isNotEmpty && glued.hasMatch(after[0]));
        buf
          ..write(tight ? r'(\S+?)' : '(.+?)')
          ..write(RegExp.escape(after));
      }
      final pattern = RegExp('$buf\$', dotAll: true);
      list.add(_Template(pattern, km, fixed.length));
    });
    // Most specific (most fixed text) first.
    list.sort((a, b) => b.weight.compareTo(a.weight));
    return list;
  }();

  static String translate(String en, [int depth = 0]) {
    if (!isKhmer || en.isEmpty) return en;
    final exact = kmStrings[en];
    if (exact != null) return exact;
    final cached = _cache[en];
    if (cached != null) return cached;
    // Text shown lower- or upper-cased, e.g. 'red' or 'DAY'.
    final anyCase = _lowerKeys[en.toLowerCase()];
    if (anyCase != null) return anyCase;
    final result = depth > 4 ? en : _compose(en, depth);
    _cache[en] = result;
    return result;
  }

  static String _compose(String en, int depth) {
    final trimmed = en.trim();
    if (trimmed != en) {
      final lead = en.substring(0, en.indexOf(trimmed));
      final trail = en.substring(lead.length + trimmed.length);
      return '$lead${translate(trimmed, depth + 1)}$trail';
    }
    // Long free text (journal entries, names) is left alone.
    if (en.length > 400) return en;
    for (final t in _templates) {
      final m = t.pattern.firstMatch(en);
      if (m == null) continue;
      // Khmer may reorder values with {1}, {2}…; plain {} go in order.
      var i = 0;
      return t.km.replaceAllMapped(RegExp(r'\{(\d*)\}'), (p) {
        final n = p[1]!.isEmpty ? ++i : int.parse(p[1]!);
        return n <= m.groupCount ? translate(m[n]!, depth + 1) : '';
      });
    }
    for (final sep in const [' · ', ' — ', ' – ', '\n', ': ', ', ', ' / ']) {
      if (en.contains(sep)) {
        return en
            .split(sep)
            .map((p) => translate(p, depth + 1))
            .join(sep == ', ' ? ', ' : sep);
      }
    }
    // A few known words in a row, e.g. 'Yang Fire'.
    final words = en.split(' ');
    if (words.length > 1 && words.length <= 4) {
      final latin = RegExp('[A-Za-z]');
      final ok = words.every(
        (w) => kmStrings.containsKey(w) || !latin.hasMatch(w),
      );
      if (ok && words.any(kmStrings.containsKey)) {
        return words.map((w) => kmStrings[w] ?? w).join(' ');
      }
    }
    return en;
  }

  /// Monday-first weekday initials for calendar headers.
  static List<String> get weekdayInitials => isKhmer
      ? const ['ច', 'អ', 'ពុ', 'ព្រ', 'សុ', 'ស', 'អា']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const _khmerDigits = '០១២៣៤៥៦៧៨៩';

  /// Digits 0-9 as Khmer numerals when the app is in Khmer.
  static String digits(Object n) {
    final s = '$n';
    if (!isKhmer) return s;
    return s.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => _khmerDigits[int.parse(m[0]!)],
    );
  }
}

class _Template {
  final RegExp pattern;
  final String km;
  final int weight;
  _Template(this.pattern, this.km, this.weight);
}

/// Translates [en] (English) into the app language. `{name}` in the text is
/// replaced by [args] after translation.
String tr(String en, [Map<String, Object?> args = const {}]) {
  var s = L10n.translate(en);
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}
