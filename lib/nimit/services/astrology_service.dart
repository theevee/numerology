import 'dart:math' as math;

/// Western astrology from first principles: low-precision planetary
/// longitudes (Paul Schlyter's orbital elements), accurate to roughly a
/// degree, which is plenty for sign placement.
class ZodiacSign {
  final int index; // 0 = Aries
  final String name;
  final String glyph;
  final String dates;
  final String element;
  final String modality;
  final String ruler;
  final String summary;
  final List<String> keywords;

  const ZodiacSign(
    this.index,
    this.name,
    this.glyph,
    this.dates,
    this.element,
    this.modality,
    this.ruler,
    this.summary,
    this.keywords,
  );

  /// Glyph forced to text (not emoji) presentation.
  String get symbol => '$glyph︎';
}

class PlanetPosition {
  final String name;
  final String glyph;
  final String theme;
  final double longitude; // 0..360 ecliptic

  const PlanetPosition(this.name, this.glyph, this.theme, this.longitude);

  ZodiacSign get sign => AstrologyService.signs[(longitude ~/ 30) % 12];
  double get degreeInSign => longitude % 30;
  String get symbol => '$glyph︎';
}

class Aspect {
  final PlanetPosition a;
  final PlanetPosition b;
  final String name;
  final double angle;
  final bool harmonious;
  const Aspect(this.a, this.b, this.name, this.angle, this.harmonious);
}

class BirthChart {
  final DateTime moment;
  final List<PlanetPosition> planets;
  final List<Aspect> aspects;

  /// Ecliptic longitude of the Ascendant, or null when the birth time is
  /// unknown.
  final double? ascendant;

  const BirthChart(this.moment, this.planets, this.aspects, {this.ascendant});

  PlanetPosition get sun => planets.first;
  PlanetPosition get moon => planets[1];

  /// Rising sign, or null when the birth time is unknown.
  ZodiacSign? get rising => ascendant == null
      ? null
      : AstrologyService.signs[(ascendant! ~/ 30) % 12];
}

class AstrologyService {
  static const signs = <ZodiacSign>[
    ZodiacSign(
      0,
      'Aries',
      '♈',
      'Mar 21 – Apr 19',
      'Fire',
      'Cardinal',
      'Mars',
      'Bold, pioneering and direct. You come alive when you get to start something and lead the way.',
      ['Courageous', 'Energetic', 'Direct', 'Pioneering'],
    ),
    ZodiacSign(
      1,
      'Taurus',
      '♉',
      'Apr 20 – May 20',
      'Earth',
      'Fixed',
      'Venus',
      'Steady, sensual and loyal. You build things that last and value comfort, beauty and security.',
      ['Grounded', 'Patient', 'Loyal', 'Sensual'],
    ),
    ZodiacSign(
      2,
      'Gemini',
      '♊',
      'May 21 – Jun 20',
      'Air',
      'Mutable',
      'Mercury',
      'Curious, quick and sociable. Ideas, words and connections are where you shine.',
      ['Curious', 'Witty', 'Adaptable', 'Social'],
    ),
    ZodiacSign(
      3,
      'Cancer',
      '♋',
      'Jun 21 – Jul 22',
      'Water',
      'Cardinal',
      'Moon',
      'Caring, intuitive and protective. Home and the people you love are your anchor.',
      ['Nurturing', 'Intuitive', 'Protective', 'Tender'],
    ),
    ZodiacSign(
      4,
      'Leo',
      '♌',
      'Jul 23 – Aug 22',
      'Fire',
      'Fixed',
      'Sun',
      'Confident, warm and creative. You shine when you express your true self.',
      ['Confident', 'Generous', 'Creative', 'Warm'],
    ),
    ZodiacSign(
      5,
      'Virgo',
      '♍',
      'Aug 23 – Sep 22',
      'Earth',
      'Mutable',
      'Mercury',
      'Thoughtful, precise and helpful. You find meaning in improving things and serving others.',
      ['Analytical', 'Helpful', 'Precise', 'Modest'],
    ),
    ZodiacSign(
      6,
      'Libra',
      '♎',
      'Sep 23 – Oct 22',
      'Air',
      'Cardinal',
      'Venus',
      'Gracious, fair and harmonious. You seek balance, beauty and meaningful partnership.',
      ['Diplomatic', 'Charming', 'Fair', 'Artistic'],
    ),
    ZodiacSign(
      7,
      'Scorpio',
      '♏',
      'Oct 23 – Nov 21',
      'Water',
      'Fixed',
      'Pluto & Mars',
      'Intense, perceptive and devoted. You go deep and transform whatever you touch.',
      ['Passionate', 'Perceptive', 'Loyal', 'Resilient'],
    ),
    ZodiacSign(
      8,
      'Sagittarius',
      '♐',
      'Nov 22 – Dec 21',
      'Fire',
      'Mutable',
      'Jupiter',
      'Adventurous, honest and optimistic. You are always reaching for a wider horizon.',
      ['Adventurous', 'Optimistic', 'Honest', 'Free'],
    ),
    ZodiacSign(
      9,
      'Capricorn',
      '♑',
      'Dec 22 – Jan 19',
      'Earth',
      'Cardinal',
      'Saturn',
      'Ambitious, disciplined and wise. You climb patiently and build a lasting legacy.',
      ['Ambitious', 'Disciplined', 'Responsible', 'Wise'],
    ),
    ZodiacSign(
      10,
      'Aquarius',
      '♒',
      'Jan 20 – Feb 18',
      'Air',
      'Fixed',
      'Uranus & Saturn',
      'Original, humane and forward-thinking. You see the future and care about the collective.',
      ['Inventive', 'Independent', 'Humanitarian', 'Visionary'],
    ),
    ZodiacSign(
      11,
      'Pisces',
      '♓',
      'Feb 19 – Mar 20',
      'Water',
      'Mutable',
      'Neptune & Jupiter',
      'Compassionate, dreamy and artistic. You feel deeply and sense what others cannot.',
      ['Compassionate', 'Imaginative', 'Gentle', 'Spiritual'],
    ),
  ];

  static const _planetMeta = [
    ('Sun', '☉', 'Creativity & Identity'),
    ('Moon', '☽', 'Emotional Stability'),
    ('Mercury', '☿', 'Intuition & Communication'),
    ('Venus', '♀', 'Love & Relationships'),
    ('Mars', '♂', 'Drive & Courage'),
    ('Jupiter', '♃', 'Growth & Fortune'),
    ('Saturn', '♄', 'Discipline & Lessons'),
  ];

  static const houseThemes = [
    'self, image and new beginnings',
    'money, values and self-worth',
    'communication, learning and short trips',
    'home, family and roots',
    'romance, creativity and joy',
    'health, work and daily routines',
    'partnerships and close relationships',
    'shared resources, intimacy and transformation',
    'travel, study and higher meaning',
    'career, reputation and ambitions',
    'friends, community and future hopes',
    'rest, reflection and the inner life',
  ];

  static double _rev(double x) => x - (x / 360).floorToDouble() * 360;
  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;
  static double _sin(double d) => math.sin(_rad(d));
  static double _cos(double d) => math.cos(_rad(d));

  /// Days since 1999-12-31 00:00 UT (Schlyter's epoch).
  static double _dayNumber(DateTime utc) =>
      utc.difference(DateTime.utc(1999, 12, 31)).inSeconds / 86400.0;

  static double _eccentricAnomaly(double m, double e) {
    var ee = m + _deg(e * _sin(m) * (1 + e * _cos(m)));
    for (int i = 0; i < 6; i++) {
      ee = ee - (ee - _deg(e * _sin(ee)) - m) / (1 - e * _cos(ee));
    }
    return ee;
  }

  /// Sun's geocentric rectangular position (AU) and ecliptic longitude.
  static (double, double, double) _sun(double d) {
    final w = 282.9404 + 4.70935e-5 * d;
    final e = 0.016709 - 1.151e-9 * d;
    final m = _rev(356.0470 + 0.9856002585 * d);
    final ee = _eccentricAnomaly(m, e);
    final xv = _cos(ee) - e;
    final yv = math.sqrt(1 - e * e) * _sin(ee);
    final v = _deg(math.atan2(yv, xv));
    final r = math.sqrt(xv * xv + yv * yv);
    final lon = _rev(v + w);
    return (r * _cos(lon), r * _sin(lon), lon);
  }

  static double _moon(double d) {
    final n = 125.1228 - 0.0529538083 * d;
    const i = 5.1454;
    final w = 318.0634 + 0.1643573223 * d;
    const a = 60.2666;
    const e = 0.054900;
    final mm = _rev(115.3654 + 13.0649929509 * d);
    final ee = _eccentricAnomaly(mm, e);
    final xv = a * (_cos(ee) - e);
    final yv = a * math.sqrt(1 - e * e) * _sin(ee);
    final v = _deg(math.atan2(yv, xv));
    final r = math.sqrt(xv * xv + yv * yv);
    final xh = r * (_cos(n) * _cos(v + w) - _sin(n) * _sin(v + w) * _cos(i));
    final yh = r * (_sin(n) * _cos(v + w) + _cos(n) * _sin(v + w) * _cos(i));
    var lon = _deg(math.atan2(yh, xh));

    // Main perturbations
    final ms = _rev(356.0470 + 0.9856002585 * d);
    final ls = _rev(ms + 282.9404 + 4.70935e-5 * d);
    final lm = _rev(n + w + mm);
    final dd = lm - ls;
    lon +=
        -1.274 * _sin(mm - 2 * dd) +
        0.658 * _sin(2 * dd) -
        0.186 * _sin(ms) -
        0.059 * _sin(2 * mm - 2 * dd) -
        0.057 * _sin(mm - 2 * dd + ms) +
        0.053 * _sin(mm + 2 * dd) +
        0.046 * _sin(2 * dd - ms) +
        0.041 * _sin(mm - ms) -
        0.035 * _sin(dd) -
        0.031 * _sin(mm + ms);
    return _rev(lon);
  }

  static double _planet(
    double d,
    (
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
    )
    el,
    (double, double) sunXY,
  ) {
    final n = el.$1 + el.$2 * d;
    final i = el.$3 + el.$4 * d;
    final w = el.$5 + el.$6 * d;
    final a = el.$7;
    final e = el.$8 + el.$9 * d;
    final m = _rev(el.$10 + el.$11 * d);
    final ee = _eccentricAnomaly(m, e);
    final xv = a * (_cos(ee) - e);
    final yv = a * math.sqrt(1 - e * e) * _sin(ee);
    final v = _deg(math.atan2(yv, xv));
    final r = math.sqrt(xv * xv + yv * yv);
    final xh = r * (_cos(n) * _cos(v + w) - _sin(n) * _sin(v + w) * _cos(i));
    final yh = r * (_sin(n) * _cos(v + w) + _cos(n) * _sin(v + w) * _cos(i));
    return _rev(_deg(math.atan2(yh + sunXY.$2, xh + sunXY.$1)));
  }

  static const _mercury = (
    48.3313,
    3.24587e-5,
    7.0047,
    5.00e-8,
    29.1241,
    1.01444e-5,
    0.387098,
    0.205635,
    5.59e-10,
    168.6562,
    4.0923344368,
  );
  static const _venus = (
    76.6799,
    2.46590e-5,
    3.3946,
    2.75e-8,
    54.8910,
    1.38374e-5,
    0.723330,
    0.006773,
    -1.302e-9,
    48.0052,
    1.6021302244,
  );
  static const _mars = (
    49.5574,
    2.11081e-5,
    1.8497,
    -1.78e-8,
    286.5016,
    2.92961e-5,
    1.523688,
    0.093405,
    2.516e-9,
    18.6021,
    0.5240207766,
  );
  static const _jupiter = (
    100.4542,
    2.76854e-5,
    1.3030,
    -1.557e-7,
    273.8777,
    1.64505e-5,
    5.20256,
    0.048498,
    4.469e-9,
    19.8950,
    0.0830853001,
  );
  static const _saturn = (
    113.6634,
    2.38980e-5,
    2.4886,
    -1.081e-7,
    339.3939,
    2.97661e-5,
    9.55475,
    0.055546,
    -9.499e-9,
    316.9670,
    0.0334442282,
  );

  static List<double> longitudesAt(DateTime moment) {
    final d = _dayNumber(moment.toUtc());
    final sun = _sun(d);
    final sxy = (sun.$1, sun.$2);
    return [
      sun.$3,
      _moon(d),
      _planet(d, _mercury, sxy),
      _planet(d, _venus, sxy),
      _planet(d, _mars, sxy),
      _planet(d, _jupiter, sxy),
      _planet(d, _saturn, sxy),
    ];
  }

  static List<PlanetPosition> positionsAt(DateTime moment) {
    final lons = longitudesAt(moment);
    return [
      for (int i = 0; i < lons.length; i++)
        PlanetPosition(
          _planetMeta[i].$1,
          _planetMeta[i].$2,
          _planetMeta[i].$3,
          lons[i],
        ),
    ];
  }

  /// Birth chart for a birth date. [birthMinutes] is the local clock time
  /// (minutes after midnight) and [utcOffsetMinutes] the birth place's time
  /// zone. Without a birth time, local noon is used, so the Moon may be up
  /// to ~7° off.
  static BirthChart chartFor(
    DateTime birthDate, {
    int? birthMinutes,
    int utcOffsetMinutes = 0,
  }) {
    final moment = DateTime.utc(
      birthDate.year,
      birthDate.month,
      birthDate.day,
    ).add(Duration(minutes: (birthMinutes ?? 12 * 60) - utcOffsetMinutes));
    final planets = positionsAt(moment);
    // No birth place is stored: Cambodia's time zone means Phnom Penh,
    // otherwise the centre of the time zone at a tropical latitude.
    final cambodia = utcOffsetMinutes == 420;
    return BirthChart(
      moment,
      planets,
      aspectsBetween(planets),
      ascendant: birthMinutes == null
          ? null
          : ascendantAt(
              moment,
              latitude: cambodia ? 11.56 : 15,
              longitude: cambodia ? 104.92 : utcOffsetMinutes / 4,
            ),
    );
  }

  /// Ecliptic longitude (0..360) of the Ascendant at [moment] for a place at
  /// [latitude] (north positive) and [longitude] (east positive).
  static double ascendantAt(
    DateTime moment, {
    required double latitude,
    required double longitude,
  }) {
    final jd2000 = _dayNumber(moment.toUtc()) - 1.5;
    final gmst = 280.46061837 + 360.98564736629 * jd2000;
    final ramc = (gmst + longitude) % 360;
    const eps = 23.4393;
    final y = _cos(ramc);
    final x =
        -(_sin(ramc) * _cos(eps) +
            math.tan(latitude * math.pi / 180) * _sin(eps));
    return (math.atan2(y, x) * 180 / math.pi) % 360;
  }

  static const _aspectDefs = [
    ('Conjunction', 0.0, true),
    ('Sextile', 60.0, true),
    ('Square', 90.0, false),
    ('Trine', 120.0, true),
    ('Opposition', 180.0, false),
  ];

  static List<Aspect> aspectsBetween(List<PlanetPosition> planets) {
    final result = <Aspect>[];
    for (int i = 0; i < planets.length; i++) {
      for (int j = i + 1; j < planets.length; j++) {
        var sep = (planets[i].longitude - planets[j].longitude).abs();
        if (sep > 180) sep = 360 - sep;
        for (final def in _aspectDefs) {
          final orb = def.$2 == 0 ? 8.0 : 6.0;
          if ((sep - def.$2).abs() <= orb) {
            result.add(Aspect(planets[i], planets[j], def.$1, def.$2, def.$3));
            break;
          }
        }
      }
    }
    return result;
  }

  /// Whole-sign solar house (1..12) a transiting longitude falls in, counted
  /// from the person's Sun sign.
  static int solarHouse(ZodiacSign sunSign, double longitude) =>
      ((longitude ~/ 30) - sunSign.index) % 12 + 1;

  static String ordinal(int n) {
    if (n >= 11 && n <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }
}
