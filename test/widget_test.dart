import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:numerology/main.dart';
import 'package:numerology/models/numerology_models.dart';
import 'package:numerology/services/database_service.dart';
import 'package:numerology/nimit/app_state.dart';
import 'package:numerology/nimit/screens/karmic_detail_screen.dart';
import 'package:numerology/nimit/screens/khmer_metaphysics_screen.dart';
import 'package:numerology/nimit/services/khmer_day_omen_service.dart';
import 'package:numerology/nimit/services/astro_calendar_service.dart';
import 'package:numerology/nimit/services/astrology_service.dart';
import 'package:numerology/nimit/services/astrology_insights.dart';
import 'package:numerology/nimit/screens/astro_detail_screen.dart';
import 'package:numerology/nimit/theme.dart';
import 'package:numerology/nimit/widgets/common.dart';
import 'package:numerology/nimit/services/nimit_store.dart';
import 'package:numerology/nimit/services/iching_reading.dart';
import 'package:numerology/nimit/services/iching_service.dart';

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (int i = 0; i < 40; i++) {
    await Future.delayed(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseService.instance.close().catchError((_) {});
    final path = await DatabaseService.instance.getDatabaseFilePath();
    await databaseFactory.deleteDatabase(path);
  });

  testWidgets('first launch shows the welcome splash', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.database;
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text('Get Started'));
    });
    expect(find.bySemanticsLabel('Nimit'), findsWidgets);
    expect(find.text('Get Started'), findsOneWidget);
    // Only the demo profile exists, so there is nothing to continue with.
    expect(find.textContaining('Already have a profile?'), findsNothing);
  });

  testWidgets('logged-out user picks a saved profile to continue', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'default_1',
          fullName: 'Ada Lovelace',
          birthDate: DateTime(1815, 12, 10),
          createdAt: DateTime(2026, 1, 1),
          birthMinutes: 13 * 60 + 45,
        ),
      );
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'p2',
          fullName: 'Grace Hopper',
          birthDate: DateTime(1906, 12, 9),
          createdAt: DateTime(2026, 1, 2),
        ),
      );
      await NimitStore.setSetting('onboarded', '0');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text('Get Started'));
    });

    await tester.tap(find.textContaining('Already have a profile?'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Choose your profile'), findsOneWidget);
    expect(find.text('Grace Hopper'), findsOneWidget);
    expect(find.text('Born Dec 10, 1815, 13:45'), findsOneWidget);

    await tester.tap(find.text('Ada Lovelace'));
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });
    expect(find.text("Today's Guidance"), findsWidgets);
    expect(find.text('Ada'), findsWidgets);
    final state = AppScope.read(
      tester.element(find.text("Today's Guidance").first),
    );
    expect(state.active!.id, 'default_1');
    expect(state.onboarded, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('compatibility shows all relationships on one screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'p2',
          fullName: 'Grace Hopper',
          birthDate: DateTime(1906, 12, 9),
          createdAt: DateTime(2026, 1, 2),
        ),
      );
      await DatabaseService.instance.setActiveProfileId('default_1');
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });
    await tester.ensureVisible(find.text('Compatibility'));
    await tester.pump();
    await tester.tap(find.text('Compatibility'));
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text('Compatibility Score'));
      await Future.delayed(const Duration(milliseconds: 300));
    });
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(find.byType(SegmentTabs), findsNothing);
    expect(find.text('You & Grace'), findsOneWidget);
    expect(find.text('Compatibility Score'), findsOneWidget);
    for (final kind in ['Romantic', 'Family', 'Business', 'Friends']) {
      await tester.scrollUntilVisible(
        find.text(kind),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(kind), findsOneWidget, reason: kind);
    }
    // Each relationship card speaks to this pair: Alexander is a Life Path 9,
    // Grace a Life Path 1. Friends is the card on screen after scrolling.
    expect(
      find.textContaining(
        'Alexander needs open-minded company, and Grace needs space to do their own thing.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('switch, cancel delete and delete profiles from Home', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'p2',
          fullName: 'Grace Hopper',
          birthDate: DateTime(1906, 12, 9),
          createdAt: DateTime(2026, 1, 2),
        ),
      );
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'default_1',
          fullName: 'Ada Lovelace',
          birthDate: DateTime(1815, 12, 10),
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });
    expect(find.text('Ada'), findsOneWidget);

    Future<void> settle() async {
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    // Tap the name to open the switcher; the active profile is listed first.
    await tester.tap(find.text('Ada'));
    await settle();
    expect(find.text('Tap a person to see their readings'), findsOneWidget);
    expect(find.text('Viewing'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ada Lovelace')).dy,
      lessThan(tester.getTopLeft(find.text('Grace Hopper')).dy),
    );

    // Switch to Grace: the sheet closes and Home updates.
    await tester.runAsync(() async {
      await tester.tap(find.text('Grace Hopper'));
      await _pumpUntil(tester, find.text('Grace'));
    });
    await settle();
    expect(find.text('Grace'), findsOneWidget);
    expect(find.text('Now viewing Grace Hopper'), findsOneWidget);

    // Delete asks first; cancelling keeps the profile.
    await tester.tap(find.text('Grace'));
    await settle();
    await tester.tap(find.byTooltip('Profile options').last);
    await settle();
    await tester.tap(find.text('Delete'));
    await settle();
    expect(find.text('Delete Ada Lovelace?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle();
    expect(find.text('Ada Lovelace'), findsOneWidget);

    // Confirming removes it, and the last profile cannot be deleted.
    await tester.tap(find.byTooltip('Profile options').last);
    await settle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Delete'));
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await settle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await _pumpUntil(tester, find.text('Ada Lovelace'));
      for (
        int i = 0;
        i < 10 && find.text('Ada Lovelace').evaluate().isNotEmpty;
        i++
      ) {
        await Future.delayed(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));
      }
    });
    await settle();
    expect(find.text('Ada Lovelace'), findsNothing);
    await tester.tap(find.byTooltip('Profile options'));
    await settle();
    final deleteItem = tester.widget<PopupMenuItem<Object?>>(
      find.ancestor(
        of: find.text('Delete'),
        matching: find.byWidgetPredicate((w) => w is PopupMenuItem),
      ),
    );
    expect(deleteItem.enabled, isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('onboarded user sees home and can open features', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.database;
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });

    for (final label in const [
      "Today's Guidance",
      'Numerology',
      'Astrology',
      'BaZi',
      'I Ching',
      'Compatibility',
      'Khmer Metaphysics',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Your Personal Guide'), findsNothing);

    // Open Numerology detail.
    await tester.tap(find.text('Numerology'));
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text('Your Life Path Number'));
    });
    expect(find.text('Your Life Path Number'), findsOneWidget);
    for (final tab in ['Overview', 'Calendar', 'Advanced']) {
      expect(find.text(tab), findsWidgets, reason: tab);
    }
    // Core numbers are cards that open their own detail page.
    await tester.ensureVisible(find.text('Destiny'));
    await tester.pump();
    await tester.tap(find.text('Destiny'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your Destiny Number'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Personality'), findsOneWidget);
    expect(find.text('Attitude'), findsOneWidget);

    // Karmic lessons are listed and open a detail page.
    final lessonChip = find.descendant(
      of: find.byType(KarmicNumberRow),
      matching: find.byType(InkWell),
    );
    await tester.scrollUntilVisible(
      find.text('Karmic Lessons'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    if (lessonChip.evaluate().isNotEmpty) {
      await tester.ensureVisible(lessonChip.first);
      await tester.pump();
      await tester.tap(lessonChip.first);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('What you are here to learn'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_left).last);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }
    // Calendar shows the personal cycles; Advanced is the full analysis.
    await tester.tap(find.text('Calendar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Personal Month'), findsWidgets);
    expect(find.text('Personal Day'), findsWidgets);
    await tester.tap(find.text('Overview').first);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Open BaZi detail.
    await tester.tap(find.text('BaZi'));
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text('Four Pillars'));
    });
    // Overview has the pillars and the reading; strength is in Advanced.
    expect(find.text('Four Pillars'), findsOneWidget);
    expect(find.text('Luck Cycles'), findsOneWidget);
    expect(find.text('Year Cycles'), findsOneWidget);
    for (final tab in ['Overview', 'Calendar', 'Advanced']) {
      expect(find.text(tab), findsOneWidget);
    }
    // Let the page finish sliding in before tapping its tabs.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    // The year strip opens on this year, and each tile opens its reading.
    await tester.scrollUntilVisible(
      find.text('This year'),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.text('This year'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Annual Pillar'), findsWidgets);
    await tester.tap(find.byIcon(Icons.chevron_left).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Advanced'));
    await tester.pump(const Duration(milliseconds: 300));
    // Advanced opens on Cycles; Strength is the second section.
    expect(find.text('Day Master Strength'), findsNothing);
    await tester.tap(find.text('Strength'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Day Master Strength'), findsOneWidget);
    // Annual pillars open a detail page with elements, Ten Gods and stars.
    await tester.tap(find.text('Cycles'));
    await tester.pump(const Duration(milliseconds: 300));
    final thisYear = find.textContaining('This year');
    await tester.ensureVisible(thisYear);
    await tester.pump();
    await tester.tap(thisYear);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Element Energy'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Suggestions'),
      find.byType(Scrollable).last,
      const Offset(0, -300),
    );
    expect(find.text('Suggestions'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Calendar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Nobleman Days'), findsOneWidget);
    await tester.tap(find.text('Overview'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Guidance tab shows today's guidance from each system.
    await tester.tap(find.text('Guidance'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Personal Day'), findsOneWidget);
    expect(find.text('Personal Year'), findsOneWidget);
    await tester.tap(find.text('BaZi').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Day Pillar'), findsOneWidget);
    expect(find.text('Year Pillar'), findsOneWidget);

    // More tab shows the profile/settings screen.
    await tester.tap(find.text('More'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.text('My Chart'), findsNothing);
    expect(find.text('Daily reminders'), findsNothing);
    // Log Out sits right below Help & Support.
    expect(
      tester.getTopLeft(find.text('Log Out')).dy,
      greaterThan(tester.getTopLeft(find.text('Help & Support')).dy),
    );
    // Profiles are switched right on the More screen; the old card is gone.
    await tester.scrollUntilVisible(
      find.text('Viewing'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Viewing'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 2000));
    await tester.pump(const Duration(milliseconds: 200));

    // Language switcher sits at the top, My Profile and Journal are gone,
    // and the choice persists.
    expect(find.text('My Profile'), findsNothing);
    expect(find.text('Journal'), findsNothing);
    final langY = tester.getTopLeft(find.text('Language')).dy;
    expect(langY, lessThan(tester.getTopLeft(find.text('Settings')).dy));
    await tester.tap(find.text('Language'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Khmer'), findsOneWidget);
    final state = AppScope.read(tester.element(find.text('Language').first));
    await tester.runAsync(() async {
      await state.setLanguage('km');
      expect(await NimitStore.getSetting('language'), 'km');
    });
    // The app rebuilds in Khmer; let its database reads finish.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(state.language, 'km');
    expect(find.text('ខ្មែរ'), findsWidgets);
    expect(find.text('ភាសា'), findsOneWidget);

    // Tear down the app so no animation timers are left pending.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('I Ching insight shows the answer, lines and details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.database;
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });
    // Centre the tile so the bottom nav bar does not cover it.
    Scrollable.ensureVisible(
      tester.element(find.text('I Ching').first),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('I Ching').first);
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text('Get Deeper Insight'));
    });
    await tester.ensureVisible(find.text('Get Deeper Insight'));
    await tester.tap(find.text('Get Deeper Insight'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('The Answer'), findsOneWidget);
    expect(find.text('Changing Lines'), findsOneWidget);
    final sheet = find.byType(Scrollable).last;
    for (final title in [
      'Your Six Lines',
      'The Two Trigrams',
      'Hidden Influence',
    ]) {
      await tester.dragUntilVisible(
        find.text(title),
        sheet,
        const Offset(0, -200),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(title), findsOneWidget);
    }
    // Six line rows, top to bottom.
    expect(find.textContaining('Line 1 · '), findsWidgets);
    expect(find.textContaining('Line 6 · '), findsWidgets);
    expect(find.text('Write a Reflection'), findsNothing);
    expect(find.text('Reflect'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  test('I Ching reading picks the main line by the traditional rules', () {
    final at = DateTime(2026, 1, 1);
    // One changing line (line 3, old yin): it is the main line.
    var r = IChingReading(IChingCast([7, 8, 6, 7, 8, 7], at));
    expect(r.mainLine?.position, 3);
    expect(r.outcomeLeads, isFalse);
    // Two changing lines: the upper one leads.
    r = IChingReading(IChingCast([9, 8, 7, 7, 6, 7], at));
    expect(r.mainLine?.position, 5);
    // Four changing lines: the outcome hexagram leads, no single line.
    r = IChingReading(IChingCast([9, 6, 9, 6, 7, 8], at));
    expect(r.mainLine, isNull);
    expect(r.outcomeLeads, isTrue);
    // Line 1 yang is in place; line 2 yang is not.
    r = IChingReading(IChingCast([7, 7, 8, 8, 8, 8], at));
    expect(r.lines[0].inPlace, isTrue);
    expect(r.lines[1].inPlace, isFalse);
    // Line 1 (yang) is answered by line 4 (yin).
    expect(r.answered(r.lines[0]), isTrue);
    // Nuclear hexagram of The Creative is The Creative.
    expect(IChingReading(IChingCast([7, 7, 7, 7, 7, 7], at)).nuclear.number, 1);
  });

  testWidgets('tapping the Home logo opens About Nimit', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.runAsync(() async {
      await DatabaseService.instance.database;
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });

    await tester.tap(find.byKey(const Key('home-logo')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('What Nimit Covers'), findsOneWidget);
    expect(
      find.textContaining('your personal metaphysics companion'),
      findsOneWidget,
    );
    final sheet = find.byType(BottomSheet);
    for (final topic in const [
      'Numerology',
      'Astrology',
      'BaZi',
      'Khmer Metaphysics',
      'Compatibility',
      'I Ching',
    ]) {
      final inSheet = find.descendant(of: sheet, matching: find.text(topic));
      await tester.scrollUntilVisible(
        inSheet,
        200,
        scrollable: find
            .descendant(of: sheet, matching: find.byType(Scrollable))
            .first,
      );
      expect(inSheet, findsOneWidget, reason: topic);
    }
    await tester.scrollUntilVisible(
      find.text('Good to Know'),
      200,
      scrollable: find
          .descendant(of: sheet, matching: find.byType(Scrollable))
          .first,
    );
    expect(find.textContaining('stay on your device'), findsOneWidget);
  });

  testWidgets('detail screens keep content above the navigation bar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(400, 800),
            padding: EdgeInsets.only(top: 24, bottom: 48),
          ),
          child: DetailScaffold(
            title: 'Test',
            body: SizedBox.expand(key: Key('body')),
          ),
        ),
      ),
    );
    expect(tester.getBottomLeft(find.byKey(const Key('body'))).dy, 800 - 48);
  });

  testWidgets('swiping switches detail tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    var tab = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => DetailScaffold(
            title: 'Test',
            tabs: const ['A', 'B', 'C'],
            selectedTab: tab,
            onTabChanged: (i) => setState(() => tab = i),
            body: ListView(
              children: [SizedBox(height: 600, child: Text('Tab $tab'))],
            ),
          ),
        ),
      ),
    );
    Future<void> swipe(double dx) async {
      await tester.fling(find.text('Tab $tab'), Offset(dx, 0), 800);
      await tester.pumpAndSettle();
    }

    await swipe(-300);
    expect(tab, 1);
    await swipe(-300);
    expect(tab, 2);
    await swipe(-300); // already on the last tab
    expect(tab, 2);
    await swipe(300);
    expect(tab, 1);
    // A vertical scroll does not change tab.
    await tester.drag(find.text('Tab 1'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tab, 1);
  });

  testWidgets('Khmer metaphysics calendar marks holidays and sacred days', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.pumpWidget(
      MaterialApp(
        theme: NimitTheme.light,
        home: const KhmerMetaphysicsScreen(),
      ),
    );
    await tester.pump();
    expect(find.text('Khmer Metaphysics'), findsOneWidget);
    expect(find.text('Good days'), findsOneWidget);
    await tester.tap(find.text('Calendar'));
    await tester.pump();
    expect(find.text('Public holiday'), findsOneWidget);
    // Move to a month known to hold holidays and check its list.
    final now = DateTime.now();
    final months = (2026 - now.year) * 12 + 11 - now.month;
    for (var i = 0; i < months.abs(); i++) {
      await tester.tap(
        find.byTooltip(months > 0 ? 'Next month' : 'Previous month'),
      );
      await tester.pump();
    }
    expect(find.text('November 2026'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('In November'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pump();
    expect(find.textContaining('Independence Day'), findsWidgets);
    expect(find.textContaining('Water Festival'), findsWidgets);
    await tester.tap(find.text('Advanced'));
    await tester.pump();
    expect(find.text('The seven day omens'), findsOneWidget);
  });

  test('astro calendar finds the December 2026 new and full moons', () {
    bool near(DateTime d, AstroEventKind k) => [
      for (var i = -1; i <= 1; i++)
        ...AstroCalendarService.dayOf(
          DateTime(d.year, d.month, d.day + i),
        ).events,
    ].any((e) => e.kind == k);
    // New moon 9 Dec 2026, full moon 24 Dec 2026.
    expect(near(DateTime(2026, 12, 9), AstroEventKind.newMoon), isTrue);
    expect(near(DateTime(2026, 12, 24), AstroEventKind.fullMoon), isTrue);
    expect(
      AstroCalendarService.dayOf(DateTime(2026, 12, 24)).illumination,
      greaterThan(0.95),
    );
  });

  testWidgets('astrology placements and aspects open full readings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    final leo = AstrologyService.signs[4];
    await tester.pumpWidget(
      MaterialApp(
        home: AstroPlacementScreen(
          placement: 'Rising',
          sign: leo,
          caption: 'Your Rising Sign',
          degree: 12.4,
        ),
      ),
    );
    expect(find.text('Rising in Leo'), findsWidgets);
    expect(find.text('How do I meet the world?'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Strengths'), 300);
    await tester.scrollUntilVisible(find.text('Challenges'), 300);
    await tester.scrollUntilVisible(find.text('Compatibility'), 300);
    expect(AstrologyInsights.harmonious(leo).map((s) => s.name), [
      'Aries',
      'Gemini',
      'Libra',
      'Sagittarius',
      'Aquarius',
    ]);

    final chart = AstrologyService.chartFor(DateTime(1990, 5, 1));
    final aspect = chart.aspects.first;
    await tester.pumpWidget(
      MaterialApp(home: AspectDetailScreen(aspect: aspect)),
    );
    await tester.scrollUntilVisible(find.text('The planets involved'), 300);
    await tester.tap(find.text('${aspect.a.name} in ${aspect.a.sign.name}'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Birth chart'), findsOneWidget);
  });

  test('rising sign needs a birth time and matches a known chart', () {
    // J2000 noon at Greenwich: Ascendant about 24° Aries.
    final asc = AstrologyService.ascendantAt(
      DateTime.utc(2000, 1, 1, 12),
      latitude: 51.48,
      longitude: 0,
    );
    expect(asc, closeTo(24.0, 1.0));
    expect(AstrologyService.chartFor(DateTime(1990, 5, 1)).rising, isNull);
    expect(
      AstrologyService.chartFor(
        DateTime(1990, 5, 1),
        birthMinutes: 8 * 60,
        utcOffsetMinutes: 420,
      ).rising,
      isNotNull,
    );
  });

  test('day omens follow the year and weekday table', () {
    // Rat (0): Mon សុខ … Sun ជ័យ; Horse (6): Mon អន្តរាយ; Pig (11): Sun លាភ.
    expect(KhmerDayOmenService.omenOf(0, DateTime.monday), DayOmen.sok);
    expect(KhmerDayOmenService.omenOf(0, DateTime.sunday), DayOmen.chey);
    expect(KhmerDayOmenService.omenOf(6, DateTime.monday), DayOmen.antarai);
    expect(KhmerDayOmenService.omenOf(6, DateTime.sunday), DayOmen.sok);
    expect(KhmerDayOmenService.omenOf(11, DateTime.monday), DayOmen.sith);
    expect(KhmerDayOmenService.omenOf(11, DateTime.sunday), DayOmen.leab);
    expect(KhmerDayOmenService.omenOf(3, DateTime.wednesday), DayOmen.chey);
  });

  testWidgets('compare-with sheet scrolls and keeps Add reachable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    final ids = [for (var i = 0; i < 12; i++) 'many_$i'];
    await tester.runAsync(() async {
      for (final (i, id) in ids.indexed) {
        await DatabaseService.instance.saveProfile(
          NumerologyProfile(
            id: id,
            fullName: 'Person ${String.fromCharCode(65 + i)}',
            birthDate: DateTime(1990, 1, i + 1),
            createdAt: DateTime(2026, 1, 1),
          ),
        );
      }
      await DatabaseService.instance.setActiveProfileId('default_1');
      await NimitStore.setSetting('onboarded', '1');
      await tester.pumpWidget(const NumerologyApp());
      await _pumpUntil(tester, find.text("Today's Guidance"));
    });
    await tester.ensureVisible(find.text('Compatibility'));
    await tester.pump();
    await tester.tap(find.text('Compatibility'));
    await tester.runAsync(() async {
      await _pumpUntil(tester, find.text('Change'));
    });
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Change'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Compare with'), findsOneWidget);
    // The add row is pinned, so it can be tapped without scrolling.
    await tester.tap(find.text('Add someone new'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Add a Person'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      for (final id in ids) {
        await DatabaseService.instance.deleteProfile(id);
      }
    });
  });
}
