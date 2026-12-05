import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numerology/constants/numerology_interpretations.dart';
import 'package:numerology/nimit/screens/numerology_screen.dart';

void main() {
  test('meaningOf falls back for master numbers and 0', () {
    expect(NumerologyInterpretations.meaningOf(7).number, 7);
    expect(NumerologyInterpretations.meaningOf(33).number, isNot(0));
    expect(
      NumerologyInterpretations.meaningOf(0),
      same(NumerologyInterpretations.notEnoughLetters),
    );
  });

  testWidgets('a 0 core number (name with no vowels) opens without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CoreNumberScreen(
          core: CoreNumber(
            'Soul Urge',
            'What your heart truly desires',
            0,
            (m) => m.soulUrgeDescription,
            Colors.pink,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Not enough letters'), findsOneWidget);
    expect(find.text('Strengths'), findsNothing);
  });
}
