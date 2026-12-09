import 'package:flutter_test/flutter_test.dart';
import 'package:numerology/nimit/l10n/l10n.dart';

void main() {
  setUp(() => L10n.setLanguage('km'));
  tearDown(() => L10n.setLanguage('en'));

  test('time zone labels translate part by part', () {
    expect(
      tr('UTC+7 · Cambodia, Vietnam, Laos'),
      'UTC+7 · កម្ពុជា, វៀតណាម, ឡាវ',
    );
    // "Perth" ends in "th"; the '{}th' ordinal must not swallow the label.
    expect(
      tr('UTC+8 · China, Singapore, Philippines, Perth'),
      'UTC+8 · ចិន, សិង្ហបុរី, ហ្វីលីពីន, ភឺត',
    );
  });

  test('ordinals still translate', () {
    expect(tr('5th'), 'ទី៥');
  });
}
