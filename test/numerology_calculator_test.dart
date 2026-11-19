// Tests for Soul Urge and Personality calculations
import 'package:flutter_test/flutter_test.dart';
import 'package:numerology/constants/numerology_interpretations.dart';
import 'package:numerology/models/numerology_models.dart';
import 'package:numerology/services/numerology_calculator.dart';

void main() {
  group('Soul Urge and Personality', () {
    test('John Doe', () {
      final soul = NumerologyCalculator.calculateSoulUrge('John Doe');
      final personality = NumerologyCalculator.calculatePersonality('John Doe');
      expect(soul.number, 8, reason: 'Soul Urge should be 8');
      expect(personality.number, 9, reason: 'Personality should be 9');
    });

    test('Emily', () {
      final soul = NumerologyCalculator.calculateSoulUrge('Emily');
      final personality = NumerologyCalculator.calculatePersonality('Emily');
      expect(soul.number, 3, reason: 'Soul Urge should be 3');
      expect(personality.number, 7, reason: 'Personality should be 7');
    });
  });

  group('Business Number suggestions', () {
    List<BusinessNumberSuggestion> suggest({
      int lifePath = 8,
      int destiny = 4,
      int soulUrge = 1,
    }) => NumerologyCalculator.suggestBusinessNumbers(
      lifePath: lifePath,
      destiny: destiny,
      soulUrge: soulUrge,
    );

    test('ranks every digit 1..9 exactly once, highest affinity first', () {
      final suggestions = suggest();
      expect(suggestions, hasLength(9));
      expect(suggestions.map((s) => s.number).toSet(), {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
      });
      for (var i = 1; i < suggestions.length; i++) {
        expect(
          suggestions[i - 1].affinityScore,
          greaterThanOrEqualTo(suggestions[i].affinityScore),
          reason: 'suggestions must be sorted by descending affinity',
        );
      }
    });

    test('every person gets at least one recommended number', () {
      for (var lp = 1; lp <= 9; lp++) {
        for (var de = 1; de <= 9; de++) {
          final suggestions = suggest(lifePath: lp, destiny: de, soulUrge: de);
          expect(
            suggestions.where((s) => s.isRecommended),
            isNotEmpty,
            reason: 'Life Path $lp / Destiny $de produced no recommendation',
          );
        }
      }
    });

    test('scores stay within 0..100 and carry a venture style', () {
      for (final s in suggest()) {
        expect(s.affinityScore, inInclusiveRange(0, 100));
        expect(s.ventureStyle, isNotEmpty);
      }
    });

    test('weights Life Path above Destiny and Soul Urge', () {
      final factors = suggest().first.factors;
      expect(
        factors.map((f) => f.label),
        containsAllInOrder(['Life Path', 'Destiny', 'Soul Urge']),
      );
      expect(factors.first.weight, closeTo(0.5, 0.001));
      expect(factors[1].weight, closeTo(0.3, 0.001));
      expect(factors[2].weight, closeTo(0.2, 0.001));
      expect(
        factors.fold<double>(0, (sum, f) => sum + f.weight),
        closeTo(1.0, 0.001),
      );
    });

    test('normalizes Master Numbers onto the single-digit grid', () {
      // Life Path 11 must score identically to Life Path 2.
      final master = suggest(lifePath: 11);
      final base = suggest(lifePath: 2);
      expect(
        master.map((s) => '${s.number}:${s.affinityScore}').toList(),
        base.map((s) => '${s.number}:${s.affinityScore}').toList(),
      );
      expect(master.first.factors.first.personalNumber, 2);
    });

    test('renormalizes weights when a name number is unavailable', () {
      // A letterless name yields Destiny 0 and Soul Urge 0; Life Path carries it.
      final suggestions = suggest(destiny: 0, soulUrge: 0);
      final factors = suggestions.first.factors;
      expect(factors, hasLength(1));
      expect(factors.single.label, 'Life Path');
      expect(factors.single.weight, closeTo(1.0, 0.001));
      expect(suggestions.first.affinityScore, factors.single.harmony);
    });

    test('falls back to a neutral score when nothing is computable', () {
      final suggestions = NumerologyCalculator.suggestBusinessNumbers(
        lifePath: 0,
        destiny: 0,
        soulUrge: 0,
      );
      expect(suggestions, hasLength(9));
      for (final s in suggestions) {
        expect(s.factors, isEmpty);
        expect(s.affinityScore, 78);
      }
    });

    test('fit tiers follow the affinity score', () {
      for (final s in suggest()) {
        final expected = s.affinityScore >= 90
            ? BusinessFit.excellent
            : s.affinityScore >= 82
            ? BusinessFit.favorable
            : s.affinityScore >= 72
            ? BusinessFit.neutral
            : BusinessFit.strained;
        expect(s.fit, expected, reason: 'score ${s.affinityScore}');
      }
    });

    test('exposes a readable calculation trail', () {
      final best = suggest().first;
      expect(best.calculationTrail, contains('Life Path'));
      expect(best.calculationTrail, contains('weight 50%'));
      expect(
        best.calculationTrail,
        contains('Affinity ${best.affinityScore}%'),
      );
    });

    test('every suggestible number has business guidance', () {
      for (var n = 1; n <= 9; n++) {
        expect(NumerologyInterpretations.businessVentureStyles[n], isNotEmpty);
        expect(
          NumerologyInterpretations.numberMeanings[n]!.businessDescription,
          isNotEmpty,
        );
      }
    });

    test('is included in the generated full report', () {
      final profile = NumerologyProfile(
        id: 'test_1',
        fullName: 'John Doe',
        birthDate: DateTime(1990, 5, 14),
        createdAt: DateTime(2026, 1, 1),
      );
      final report = NumerologyCalculator.generateReport(profile);
      expect(report.businessSuggestions, hasLength(9));
      expect(report.businessSuggestions.first.isRecommended, isTrue);
    });
  });

  group('Harmony helper', () {
    test('is symmetric across the pairing grid', () {
      for (var a = 1; a <= 9; a++) {
        for (var b = 1; b <= 9; b++) {
          expect(
            NumerologyCalculator.harmonyBetween(a, b),
            NumerologyCalculator.harmonyBetween(b, a),
          );
        }
      }
    });

    test('maps Master Numbers onto their single-digit base', () {
      expect(NumerologyCalculator.toSingleDigitBase(11), 2);
      expect(NumerologyCalculator.toSingleDigitBase(22), 4);
      expect(NumerologyCalculator.toSingleDigitBase(33), 6);
      expect(NumerologyCalculator.toSingleDigitBase(7), 7);
      expect(
        NumerologyCalculator.harmonyBetween(11, 6),
        NumerologyCalculator.harmonyBetween(2, 6),
      );
    });
  });

  group('Karmic debts', () {
    test('found anywhere in the reduction chain', () {
      expect(NumerologyCalculator.reductionChain(49), [49, 13, 4]);
      expect(NumerologyCalculator.debtIn(49), 13);
      expect(NumerologyCalculator.debtIn(16), 16);
      expect(NumerologyCalculator.debtIn(67), 13);
      expect(NumerologyCalculator.debtIn(22), isNull);
      expect(NumerologyCalculator.debtIn(7), isNull);
    });

    test('Destiny total of 16 is a 16/7 debt', () {
      final debts = NumerologyCalculator.detectNameKarmicDebts('Lucy');
      final destiny = debts.where((d) => d.source.startsWith('Destiny'));
      expect(destiny.single.number, 16);
      expect(destiny.single.source, 'Destiny 16/7');
    });

    test('birth day, Life Path and name debts are combined', () {
      final birth = DateTime(1990, 1, 13);
      final lp = NumerologyCalculator.calculateLifePath(birth);
      final debts = NumerologyCalculator.detectKarmicDebts(birth, 'Lucy', lp);
      expect(debts.first.source, 'Born on Day 13');
      expect(debts.any((d) => d.source.startsWith('Destiny')), isTrue);
    });
  });

  group('Life Path (every digit added)', () {
    test('adds every digit and shows each reduction step', () {
      final r = NumerologyCalculator.calculateLifePath(DateTime(1986, 11, 29));
      expect(r.number, 1);
      expect(r.digitTotal, 37);
      expect(r.calculationTrail, '2+9+1+1+1+9+8+6 = 37 → 3+7 = 10 → 1+0 = 1');
    });

    test('keeps master numbers 11 and 33', () {
      final eleven = NumerologyCalculator.calculateLifePath(
        DateTime(1980, 2, 9),
      );
      expect(eleven.number, 11);
      expect(eleven.calculationTrail, '0+9+0+2+1+9+8+0 = 29 → 2+9 = 11');

      final thirtyThree = NumerologyCalculator.calculateLifePath(
        DateTime(1987, 3, 14),
      );
      expect(thirtyThree.number, 33);
      expect(thirtyThree.calculationTrail, '1+4+0+3+1+9+8+7 = 33');
    });

    test('reaches beyond 27', () {
      final r = NumerologyCalculator.calculateLifePath(DateTime(1999, 9, 29));
      expect(r.digitTotal, 48);
      expect(r.number, 3);
    });
  });
}
