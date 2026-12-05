import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numerology/nimit/widgets/common.dart';

/// Runs [typed] through the name-field filters, as if pasted into an empty
/// field.
String _filter(String typed) {
  var value = TextEditingValue(
    text: typed,
    selection: TextSelection.collapsed(offset: typed.length),
  );
  for (final f in latinNameInput) {
    value = f.formatEditUpdate(TextEditingValue.empty, value);
  }
  return value.text;
}

void main() {
  test('Latin names, with accents and punctuation, pass through', () {
    expect(_filter('Mary-Jane O’Neil'), 'Mary-Jane O’Neil');
    expect(_filter("José Núñez Jr."), "José Núñez Jr.");
  });

  test('Khmer script and digits are blocked', () {
    expect(_filter('សុខា'), '');
    expect(_filter('Sok សុខា Dara'), 'Sok  Dara');
    expect(_filter('Dara 2024'), 'Dara ');
  });
}
