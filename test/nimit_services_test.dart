import 'package:flutter_test/flutter_test.dart';
import 'package:numerology/nimit/services/khmer_calendar_service.dart';
import 'package:numerology/nimit/services/astrology_service.dart';
import 'package:numerology/nimit/services/bazi_reading.dart';
import 'package:numerology/nimit/services/bazi_service.dart';
import 'package:numerology/nimit/services/iching_service.dart';
import 'package:numerology/nimit/services/karmic_content.dart';
import 'package:numerology/nimit/services/khmer_year_service.dart';
import 'package:numerology/nimit/services/life_graph_service.dart';

String pillar(Pillar p) => '${p.stem.char}${p.branch.char}';

double angleDiff(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  group('BaZi', () {
    test('2000-01-01 is a 戊午 day in a 己卯 year, 丙子 month', () {
      final c = BaziService.chartFor(DateTime(2000, 1, 1));
      expect(pillar(c.day), '戊午');
      expect(pillar(c.year), '己卯');
      expect(pillar(c.month), '丙子');
      expect(c.hour, isNull);
    });

    test('year turns at Li Chun (Feb 4)', () {
      expect(pillar(BaziService.chartFor(DateTime(1984, 2, 3)).year), '癸亥');
      final c = BaziService.chartFor(DateTime(1984, 2, 10));
      expect(pillar(c.year), '甲子');
      expect(pillar(c.month), '丙寅');
    });

    test('element percentages add up to 100', () {
      final c = BaziService.chartFor(DateTime(1995, 1, 11));
      expect(c.elementPercents.values.fold<int>(0, (a, b) => a + b), 100);
    });

    test('hour pillar for 甲 day at midnight is 甲子', () {
      expect(pillar(BaziService.hourPillar(0, const Stem(0))), '甲子');
    });
  });

  group('Astrology', () {
    // Reference longitudes for 2000-01-01 12:00 UT (J2000.0).
    final lons = AstrologyService.longitudesAt(DateTime.utc(2000, 1, 1, 12));

    test('Sun near 280.4° (Capricorn)', () {
      expect(angleDiff(lons[0], 280.4), lessThan(1));
    });
    test('Moon near 223.3° (Scorpio)', () {
      expect(angleDiff(lons[1], 223.3), lessThan(2));
    });
    test(
      'Mercury, Venus, Mars, Jupiter, Saturn near their J2000 positions',
      () {
        expect(angleDiff(lons[2], 271.9), lessThan(2));
        expect(angleDiff(lons[3], 241.6), lessThan(2));
        expect(angleDiff(lons[4], 327.9), lessThan(2));
        expect(angleDiff(lons[5], 25.2), lessThan(2));
        expect(angleDiff(lons[6], 40.4), lessThan(2));
      },
    );

    test('sun sign for a mid-August birthday is Leo', () {
      expect(
        AstrologyService.chartFor(DateTime(1990, 8, 10)).sun.sign.name,
        'Leo',
      );
    });

    test('birth time and time zone set the chart moment', () {
      final date = DateTime(1995, 1, 11);
      // Without a time: local noon. 12:00 at UTC+7 is 05:00 UTC.
      expect(
        AstrologyService.chartFor(date, utcOffsetMinutes: 420).moment,
        DateTime.utc(1995, 1, 11, 5),
      );
      // 06:30 at UTC+7 is 23:30 UTC the previous day.
      final early = AstrologyService.chartFor(
        date,
        birthMinutes: 6 * 60 + 30,
        utcOffsetMinutes: 420,
      );
      expect(early.moment, DateTime.utc(1995, 1, 10, 23, 30));
      // The Moon moves about half a degree an hour.
      final late = AstrologyService.chartFor(
        date,
        birthMinutes: 23 * 60,
        utcOffsetMinutes: 420,
      );
      final moved = (late.moon.longitude - early.moon.longitude + 360) % 360;
      expect(moved, inInclusiveRange(7, 10));
    });

    test('solar houses count from the sun sign', () {
      final leo = AstrologyService.signs[4];
      expect(AstrologyService.solarHouse(leo, 125), 1);
      expect(AstrologyService.solarHouse(leo, 95), 12);
    });
  });

  group('I Ching', () {
    IChingCast cast(List<int> lines) => IChingCast(lines, DateTime(2024));

    test('all young yang is The Creative, all young yin is The Receptive', () {
      expect(cast([7, 7, 7, 7, 7, 7]).primary.number, 1);
      expect(cast([8, 8, 8, 8, 8, 8]).primary.number, 2);
    });

    test('Water over Thunder is 3, Earth over Wind is 46', () {
      expect(cast([7, 8, 8, 8, 7, 8]).primary.number, 3);
      expect(cast([8, 7, 7, 8, 8, 8]).primary.number, 46);
    });

    test('old lines change into the relating hexagram', () {
      final c = cast([9, 9, 9, 9, 9, 9]);
      expect(c.primary.number, 1);
      expect(c.relating!.number, 2);
      expect(c.changingLines, [1, 2, 3, 4, 5, 6]);
    });

    test('all 64 hexagrams are numbered in order', () {
      for (int i = 0; i < 64; i++) {
        expect(IChingService.hexagrams[i].number, i + 1);
      }
    });

    test('encode/decode round trips', () {
      final c = cast([6, 7, 8, 9, 7, 8]);
      expect(IChingCast.decode(c.encode(), c.castAt).lines, c.lines);
    });
  });

  group('Napoleon life graph', () {
    test('25 Aug 1990: 2508 × 1990 = 4990920', () {
      final g = LifeGraphService.graphFor(DateTime(1990, 8, 25));
      expect(g.product, 4990920);
      expect(g.periods.map((p) => p.level).toList(), [4, 9, 9, 0, 9, 2, 0]);
      expect(g.periods[3].startYear, 2026);
      expect(g.periods[3].startAge, 36);
      expect(g.zeroPeriods.length, 2);
      expect(g.periodForYear(2026)!.level, 0);
    });

    test('single-digit day and month are zero-padded', () {
      expect(LifeGraphService.graphFor(DateTime(1995, 1, 5)).dayMonth, 501);
    });
  });

  group('Khmer age', () {
    test('Khmer years: 2024 Dragon Chha Sak, 2025 Snake Sapta Sak', () {
      expect(const KhmerYear(2024).khmerName, 'ឆ្នាំរោង ឆស័ក');
      expect(const KhmerYear(2025).khmerName, 'ឆ្នាំម្សាញ់ សប្តស័ក');
      expect(const KhmerYear(2025).chulaSakarat, 1387);
    });

    test('year turns at Khmer New Year, not 1 January', () {
      expect(
        KhmerYearService.khmerYearOf(DateTime(2025, 4, 13)).startYear,
        2024,
      );
      expect(
        KhmerYearService.khmerYearOf(DateTime(2025, 4, 14)).startYear,
        2025,
      );
    });

    test('born 1 Jan 2000, on 6 Nov 2026: Khmer age 28, international 26', () {
      final r = KhmerYearService.calculate(
        DateTime(2000, 1, 1),
        asOf: DateTime(2026, 11, 6),
      );
      expect(r.birthYear.animal, 'Rabbit');
      expect(r.khmerAge, 28);
      expect(r.internationalAge, 26);
      expect(r.nextNewYear, DateTime(2027, 4, 14));
    });

    test('Khmer digits', () {
      expect(KhmerYearService.khmerDigits(2569), '២៥៦៩');
    });
  });

  test('Karmic content covers lessons 1-9 and debts', () {
    for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 13, 14, 16, 19]) {
      final d = KarmicContent.of(n);
      expect(d, isNotNull, reason: '$n');
      expect(d!.learn, isNotEmpty);
      expect(d.practices, isNotEmpty);
    }
    expect(KarmicContent.of(9)!.letters, 'I, R');
    expect(KarmicContent.of(13)!.isDebt, isTrue);
  });

  test('BaZi profile birth hour adds the Hour pillar', () {
    final date = DateTime(2000, 1, 1); // 戊午 day
    expect(BaziService.chartFor(date).hour, isNull);
    final chart = BaziService.chartFor(date, hour: 0);
    // 戊 day at the Zi hour is 壬子.
    expect(pillar(chart.hour!), '壬子');
    expect(pillar(BaziService.chartFor(date, hour: 12).hour!), '戊午');
  });

  group('BaZi cycles and Nobleman', () {
    test('cycle index round-trips through all 60 pillars', () {
      for (var i = 0; i < 60; i++) {
        expect(Pillar.fromCycle(i, 'x').cycleIndex, i);
      }
      expect(Pillar.fromCycle(10, 'x').chars, '甲戌');
    });

    test('Yang year male runs forward from the month pillar', () {
      final birth = DateTime(1986, 11, 29);
      final chart = BaziService.chartFor(birth);
      expect(chart.year.chars, '丙寅');
      expect(chart.month.chars, '己亥');
      final luck = BaziService.luckCycles(birth, chart, male: true);
      expect(luck.forward, isTrue);
      expect(luck.daysToTerm, 8); // to ~7 December
      expect(luck.startAge, 3);
      expect(luck.pillars.first.pillar.chars, '庚子');
      expect(luck.pillars[1].pillar.chars, '辛丑');
      expect(luck.pillars[1].startAge, 13);
      expect(luck.pillars.first.startYear, 1989);
    });

    test('Yang year female runs backward', () {
      final birth = DateTime(1986, 11, 29);
      final chart = BaziService.chartFor(birth);
      final luck = BaziService.luckCycles(birth, chart, male: false);
      expect(luck.forward, isFalse);
      expect(luck.daysToTerm, 22); // back to ~7 November
      expect(luck.startAge, 7);
      expect(luck.pillars.first.pillar.chars, '戊戌');
    });

    test('Nobleman branches follow the classic rhyme', () {
      String of(String stem) => BaziService.noblemanBranches(
        Stem('甲乙丙丁戊己庚辛壬癸'.indexOf(stem)),
      ).map((b) => b.char).join();
      expect(of('甲'), '丑未');
      expect(of('戊'), '丑未');
      expect(of('庚'), '丑未');
      expect(of('乙'), '子申');
      expect(of('丙'), '亥酉');
      expect(of('辛'), '寅午');
      expect(of('癸'), '卯巳');
      // 2000-01-01 is a 戊午 day: a Nobleman day for 辛, not for 甲.
      expect(
        BaziService.isNoblemanDay(DateTime(2000, 1, 1), const Stem(7)),
        isTrue,
      );
      expect(
        BaziService.isNoblemanDay(DateTime(2000, 1, 1), const Stem(0)),
        isFalse,
      );
    });
  });

  group('BaZi seasonal strength', () {
    Pillar p(String label, int stem, int branch) =>
        Pillar(label, Stem(stem), Branch(branch));

    test('month season scales each element (旺相休囚死)', () {
      // 甲 Day Master in a 子 (Water) month: Water prosperous, Wood growing.
      final chart = BaziChart(
        hour: null,
        day: p('Day', 0, 0), // 甲子
        month: p('Month', 2, 0), // 丙子
        year: p('Year', 6, 0), // 庚子
      );
      expect(chart.seasonElement, WuXing.water);
      expect(chart.seasonState(WuXing.water), SeasonState.prosperous);
      expect(chart.seasonState(WuXing.wood), SeasonState.growing);
      expect(chart.seasonState(WuXing.metal), SeasonState.resting);
      expect(chart.seasonState(WuXing.earth), SeasonState.trapped);
      expect(chart.seasonState(WuXing.fire), SeasonState.dead);
      // 100-point method without an hour pillar: 76 points, DM stem unscored.
      // 庚 year stem 8 Metal, 丙 month stem 12 Fire, 子 branches all Water:
      // year 4 + month 40 + day 12.
      final pts = chart.elementPoints();
      expect(pts[WuXing.metal], 8);
      expect(pts[WuXing.fire], 12);
      expect(pts[WuXing.water], closeTo(56, 1e-9));
      expect(pts[WuXing.wood], 0);
      expect(chart.totalPoints, closeTo(76, 1e-9));
      expect(chart.seasonSupportPoints, closeTo(40, 1e-9));
      expect(chart.supportPoints, closeTo(56, 1e-9));
      expect(chart.supportRatio, closeTo(56 / 76, 1e-9));
      expect(chart.dayMasterInSeason, isTrue);
      expect(chart.isStrong, isTrue);
    });

    test('a full chart scores 100 and the season outweighs the rest', () {
      // 甲 Day Master in a 卯 (Wood) month, surrounded by Metal and Earth.
      final chart = BaziChart(
        hour: p('Hour', 6, 8), // 庚申
        day: p('Day', 0, 10), // 甲戌
        month: p('Month', 3, 3), // 丁卯
        year: p('Year', 7, 9), // 辛酉
      );
      expect(chart.totalPoints, closeTo(100, 1e-9));
      // Support: the season 卯 (乙 Wood, 40) plus 申's hidden 壬 Water
      // (0.3 × 12 = 3.6). In season, but outnumbered, so still weak.
      expect(chart.seasonSupportPoints, closeTo(40, 1e-9));
      expect(chart.supportPoints, closeTo(43.6, 1e-9));
      expect(chart.dayMasterInSeason, isTrue);
      expect(chart.isStrong, isFalse);
    });

    test('the same stems in an off-season month are weak', () {
      // 乙 Wood Day Master in a 酉 (Metal) month with Metal and Fire around it.
      final chart = BaziChart(
        hour: null,
        day: p('Day', 1, 9), // 乙酉
        month: p('Month', 7, 9), // 辛酉
        year: p('Year', 2, 6), // 丙午
      );
      expect(chart.seasonState(WuXing.wood), SeasonState.dead);
      expect(chart.dayMasterInSeason, isFalse);
      expect(chart.isStrong, isFalse);
    });

    test('in season and rooted is strong just under half support', () {
      // 17 June 2000: 庚辰 year, 壬午 month, 丙午 day. 丙 Fire in the 午
      // Fire month, sitting on 午: support 37.6 of 76 points (49%).
      final chart = BaziService.chartFor(DateTime(2000, 6, 17));
      expect(chart.day.chars, '丙午');
      expect(chart.month.chars, '壬午');
      expect(chart.year.chars, '庚辰');
      expect(chart.supportPoints, closeTo(37.6, 1e-9));
      expect(chart.dayMasterInSeason, isTrue);
      expect(chart.dayMasterRoot?.label, 'Day');
      expect(chart.isStrong, isTrue);
    });

    test('hidden stems split each branch', () {
      final shares = const Branch(2).hiddenStems; // 寅: 甲丙戊
      expect(shares.map((h) => h.$1.char).join(), '甲丙戊');
      for (var b = 0; b < 12; b++) {
        final total = Branch(b).hiddenStems.fold<double>(0, (a, h) => a + h.$2);
        expect(total, closeTo(1, 1e-9));
        // The main hidden stem shares the branch's element.
        expect(Branch(b).hiddenStems.first.$1.element, Branch(b).element);
      }
    });
  });

  group('BaZi pillar reading', () {
    test('Ten Gods for a 甲 Day Master follow element and polarity', () {
      const jia = Stem(0);
      expect(
        [for (var i = 0; i < 10; i++) TenGod.of(Stem(i), jia)],
        [
          TenGod.friend,
          TenGod.robWealth,
          TenGod.eatingGod,
          TenGod.hurtingOfficer,
          TenGod.indirectWealth,
          TenGod.directWealth,
          TenGod.sevenKillings,
          TenGod.directOfficer,
          TenGod.indirectResource,
          TenGod.directResource,
        ],
      );
    });

    // 丙寅 year, 己亥 month, 甲子 day, no hour.
    const chart = BaziChart(
      hour: null,
      day: Pillar('Day', Stem(0), Branch(0)),
      month: Pillar('Month', Stem(5), Branch(11)),
      year: Pillar('Year', Stem(2), Branch(2)),
    );
    List<String> starsOf(Pillar p) =>
        PillarReading(p, chart, annual: true).stars.map((s) => s.name).toList();

    test('a 丙午 year clashes the 子 day and is a General Star year', () {
      final names = starsOf(const Pillar('2026', Stem(2), Branch(6)));
      expect(names, contains('General Star'));
      expect(names, contains('Clash with your Day branch (spouse and home)'));
      expect(names, isNot(contains('Your Animal Year')));
    });

    test(
      'a 寅 year is the animal year, with Prosperity and Travelling Horse',
      () {
        final names = starsOf(const Pillar('2034', Stem(0), Branch(2)));
        expect(
          names,
          containsAll([
            'Your Animal Year',
            'Prosperity Star',
            'Travelling Horse',
          ]),
        );
        final luck = PillarReading(
          const Pillar('L', Stem(0), Branch(2)),
          chart,
          annual: false,
        );
        expect(
          luck.stars.map((s) => s.name),
          isNot(contains('Your Animal Year')),
        );
      },
    );

    test('readings always give a summary and suggestions', () {
      for (var c = 0; c < 60; c++) {
        final r = PillarReading(Pillar.fromCycle(c, 'Y'), chart, annual: true);
        expect(r.summary, isNotEmpty);
        expect(r.suggestions.length, greaterThanOrEqualTo(2));
        expect(['Favourable', 'Mixed', 'Challenging'], contains(r.tone));
      }
    });
  });

  group('Khmer lunar calendar', () {
    String at(String iso) =>
        KhmerCalendarService.lunarOf(DateTime.parse(iso)).label;
    List<String> on(String iso) => KhmerCalendarService.eventsOn(
      DateTime.parse(iso),
    ).map((e) => e.name).toList();

    test('lunar festivals land on their official dates', () {
      expect(at('2025-02-12'), '15 Kert, Meak');
      expect(on('2025-05-11'), contains('Visak Bochea'));
      expect(on('2025-05-15'), contains('Royal Ploughing Ceremony'));
      expect(on('2025-09-22'), contains('Pchum Ben'));
      expect(on('2025-11-05'), contains('Water Festival · Ak Ambok'));
      expect(
        on('2026-05-01'),
        containsAll(['Visak Bochea', 'International Labour Day']),
      );
      expect(on('2026-05-05'), contains('Royal Ploughing Ceremony'));
      for (final d in ['2026-10-10', '2026-10-11', '2026-10-12']) {
        expect(on(d).any((n) => n.startsWith('Pchum Ben')), isTrue, reason: d);
      }
      for (final d in ['2026-11-23', '2026-11-24', '2026-11-25']) {
        expect(
          on(d).any((n) => n.startsWith('Water Festival')),
          isTrue,
          reason: d,
        );
      }
    });

    test('2026 has a leap month, 2025 a leap day', () {
      expect(KhmerCalendarService.isLeapMonthYear(2570), isTrue);
      expect(KhmerCalendarService.isLeapDayYear(2569), isTrue);
      expect(at('2026-07-29'), '15 Kert, Second Asath');
    });

    test('sacred days fall four times a lunar month', () {
      var count = 0;
      for (
        var d = DateTime(2026, 1, 1);
        d.year == 2026;
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        if (KhmerCalendarService.lunarOf(d).isSilDay) count++;
      }
      // 13 lunar months in 2026, about four holy days each.
      expect(count, inInclusiveRange(48, 52));
      expect(
        KhmerCalendarService.lunarOf(DateTime(2026, 11, 8)).khmerLabel,
        '១៣រោច ខែអស្សុជ',
      );
    });

    test('Buddhist Era turns the day after Visak Bochea', () {
      expect(KhmerCalendarService.buddhistEra(DateTime(2026, 5, 1)), 2569);
      expect(KhmerCalendarService.buddhistEra(DateTime(2026, 5, 2)), 2570);
    });
  });
}
