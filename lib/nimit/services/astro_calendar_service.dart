import 'dart:math' as math;

import 'astrology_service.dart';

enum AstroEventKind { newMoon, fullMoon, ingress, retrograde, direct }

class AstroEvent {
  final AstroEventKind kind;
  final String title;
  final String about;
  final String glyph;

  const AstroEvent(this.kind, this.title, this.about, this.glyph);

  bool get isMoonPhase =>
      kind == AstroEventKind.newMoon || kind == AstroEventKind.fullMoon;
}

/// How the day's Moon sign sits with the person's Sun sign.
enum DayTone {
  good(
    'Supportive day',
    'The Moon flows with your Sun sign. Feelings and plans line up, so act on what matters.',
  ),
  neutral(
    'Steady day',
    'A quiet Moon for you. Keep to your routine and finish what you started.',
  ),
  challenging(
    'Testing day',
    'The Moon pulls against your Sun sign. Expect friction; slow down and avoid forcing decisions.',
  );

  final String label;
  final String about;
  const DayTone(this.label, this.about);
}

class AstroDay {
  final DateTime date;

  /// Planets at local noon, in [AstrologyService.positionsAt] order.
  final List<PlanetPosition> planets;
  final List<AstroEvent> events;

  /// Moon's angle ahead of the Sun at noon, 0..360 (0 new, 180 full).
  final double elongation;

  const AstroDay(this.date, this.planets, this.events, this.elongation);

  PlanetPosition get moon => planets[1];

  /// 0..1, the lit fraction of the Moon.
  double get illumination => (1 - math.cos(elongation * math.pi / 180)) / 2;

  bool get waxing => elongation < 180;

  String get phaseName {
    final e = elongation;
    if (e < 22.5 || e >= 337.5) return 'New Moon';
    if (e < 67.5) return 'Waxing Crescent';
    if (e < 112.5) return 'First Quarter';
    if (e < 157.5) return 'Waxing Gibbous';
    if (e < 202.5) return 'Full Moon';
    if (e < 247.5) return 'Waning Gibbous';
    if (e < 292.5) return 'Last Quarter';
    return 'Waning Crescent';
  }

  /// Relation of the Moon's sign to [sunSign].
  DayTone toneFor(ZodiacSign sunSign) =>
      AstroCalendarService.toneOf((moon.sign.index - sunSign.index) % 12);
}

/// Day-by-day sky events: Moon phases, planets changing sign and the
/// stations where a planet turns retrograde or direct. Built on the
/// low-precision positions of [AstrologyService], so times can be off by
/// about a day.
class AstroCalendarService {
  static DayTone toneOf(int signDistance) => switch (signDistance) {
    0 || 2 || 4 || 8 || 10 => DayTone.good,
    3 || 6 || 9 => DayTone.challenging,
    _ => DayTone.neutral,
  };

  static String relationName(int signDistance) => switch (signDistance) {
    0 => 'in your sign',
    2 || 10 => 'sextile your Sun',
    4 || 8 => 'trine your Sun',
    3 || 9 => 'square your Sun',
    6 => 'opposite your Sun',
    _ => 'quiet to your Sun',
  };

  static final _cache = <DateTime, AstroDay>{};

  static List<double> _lons(DateTime local) =>
      AstrologyService.longitudesAt(local.toUtc());

  static double _elong(List<double> l) => (l[1] - l[0]) % 360;

  static AstroDay dayOf(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final cached = _cache[d];
    if (cached != null) return cached;

    final start = _lons(d);
    final end = _lons(DateTime(d.year, d.month, d.day + 1));
    final before = _lons(DateTime(d.year, d.month, d.day - 1));
    final noon = AstrologyService.positionsAt(
      DateTime(d.year, d.month, d.day, 12).toUtc(),
    );
    final events = <AstroEvent>[];

    final e0 = _elong(start), e1 = _elong(end);
    if (e0 > 270 && e1 < 90) {
      final sign = noon[1].sign;
      events.add(
        AstroEvent(
          AstroEventKind.newMoon,
          'New Moon in ${sign.name}',
          'A fresh start. Set intentions and begin new projects, especially around ${sign.keywords.first.toLowerCase()}.',
          '●',
        ),
      );
    }
    if (e0 < 180 && e1 >= 180) {
      final sign = noon[1].sign;
      events.add(
        AstroEvent(
          AstroEventKind.fullMoon,
          'Full Moon in ${sign.name}',
          'A peak of energy and emotion. Finish things, celebrate progress and let go of what no longer helps you.',
          '○',
        ),
      );
    }

    // Planets other than the Moon (which changes sign every 2–3 days).
    for (var i = 0; i < start.length; i++) {
      if (i == 1) continue;
      final p = noon[i];
      final s0 = start[i] ~/ 30, s1 = end[i] ~/ 30;
      if (s0 != s1) {
        final sign = AstrologyService.signs[s1 % 12];
        events.add(
          AstroEvent(
            AstroEventKind.ingress,
            '${p.name} enters ${sign.name}',
            '${p.name}, the planet of ${p.theme.toLowerCase()}, moves into ${sign.name}: '
                '${sign.keywords.take(2).join(' and ').toLowerCase()} colour this area for a while.',
            p.symbol,
          ),
        );
      }
      if (i < 2) continue; // The Sun never turns retrograde.
      final was = _delta(before[i], start[i]);
      final now = _delta(start[i], end[i]);
      if (was > 0 && now < 0) {
        events.add(
          AstroEvent(
            AstroEventKind.retrograde,
            '${p.name} turns retrograde',
            'A time to review rather than launch: revisit plans, contracts and old ties linked to ${p.theme.toLowerCase()}.',
            p.symbol,
          ),
        );
      } else if (was < 0 && now > 0) {
        events.add(
          AstroEvent(
            AstroEventKind.direct,
            '${p.name} turns direct',
            'Things linked to ${p.theme.toLowerCase()} start moving forward again.',
            p.symbol,
          ),
        );
      }
    }

    return _cache[d] = AstroDay(
      d,
      noon,
      events,
      _elong(_lons(DateTime(d.year, d.month, d.day, 12))),
    );
  }

  /// Signed motion in degrees, unwrapped across 0°/360°.
  static double _delta(double a, double b) {
    var x = b - a;
    if (x > 180) x -= 360;
    if (x < -180) x += 360;
    return x;
  }

  /// Planets moving backwards on [date] (Mercury to Saturn).
  static List<PlanetPosition> retrogradeOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final a = _lons(d), b = _lons(DateTime(d.year, d.month, d.day + 1));
    final noon = dayOf(d).planets;
    return [
      for (var i = 2; i < a.length; i++)
        if (_delta(a[i], b[i]) < 0) noon[i],
    ];
  }

  /// The next day from [from] (inclusive), within [days], that has an event
  /// matching [test].
  static DateTime? next(
    DateTime from,
    bool Function(AstroEvent) test, {
    int days = 60,
  }) {
    for (var i = 0; i < days; i++) {
      final d = DateTime(from.year, from.month, from.day + i);
      if (dayOf(d).events.any(test)) return d;
    }
    return null;
  }
}
