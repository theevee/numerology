// Temporary: renders Google Play graphics into store/graphics.
// Run: flutter test tool/store_assets_test.dart
// App Store (6.9" iPhone, 1320 × 2868) into store/graphics/ios:
//   STORE_IOS=1 flutter test tool/store_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:numerology/main.dart';
import 'package:numerology/models/numerology_models.dart';
import 'package:numerology/services/database_service.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:numerology/nimit/services/nimit_store.dart';
import 'package:numerology/nimit/theme.dart';
import 'package:numerology/nimit/widgets/art.dart';
import 'package:numerology/nimit/widgets/common.dart';

const _out = 'store/graphics';

Future<void> _font(String family, String path) async {
  final l = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await l.load();
}

Future<void> _loadFonts() async {
  const s = '/System/Library/Fonts/Supplemental';
  final flutter = Platform.environment['FLUTTER_ROOT']!;
  await _font('Roboto', '$s/Arial Unicode.ttf');
  await _font('Georgia', '$s/Georgia.ttf');
  await _font('Khmer Sangam MN', '$s/Khmer Sangam MN.ttf');
  await _font('Apple Symbols', '/System/Library/Fonts/Apple Symbols.ttf');
  await _font(
    'MaterialIcons',
    '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

Future<void> _save(ui.Image img, String path) async {
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

Future<void> _screen(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final rv = tester.binding.renderViews.first;
    final layer = rv.debugLayer! as OffsetLayer;
    await _save(await layer.toImage(rv.paintBounds, pixelRatio: 1), path);
  });
}

Future<void> _settle(WidgetTester tester, [int n = 14]) async {
  for (var i = 0; i < n; i++) {
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Renders [child] at [size] logical pixels × [ratio] into [path].
Future<void> _widget(
  WidgetTester tester,
  Widget child,
  Size size,
  double ratio,
  String path,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: NimitTheme.light,
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    ),
  );
  await _settle(tester, 8);
  await tester.runAsync(() async {
    final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await _save(await b.toImage(pixelRatio: ratio), path);
  });
}

Widget _feature(String title, String subtitle) => Material(
  child: Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/home_bg.jpg',
        fit: BoxFit.cover,
        alignment: const Alignment(0, 0.15),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              NimitColors.nightDeep.withValues(alpha: 0.85),
              NimitColors.nightDeep.withValues(alpha: 0.35),
              Colors.transparent,
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(56, 40, 40, 40),
        child: Row(
          children: [
            const NimitLogo(height: 300),
            const SizedBox(width: 40),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: kSerif,
                      fontFamilyFallback: [
                        'Khmer Sangam MN',
                        ...kSerifFallback,
                      ],
                      fontSize: 40,
                      height: 1.25,
                      color: Color(0xFFF3E7D3),
                      shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontFamilyFallback: ['Khmer Sangam MN'],
                      fontSize: 20,
                      height: 1.5,
                      color: NimitColors.goldSoft,
                      shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('store graphics', (tester) async {
    await tester.runAsync(_loadFonts);
    kDrawEmoji = false;
    tester.view.physicalSize = const Size(1200, 700);
    tester.view.devicePixelRatio = 1;
    final ios = Platform.environment['STORE_IOS'] == '1';

    if (!ios) {
      // App icon, 512 × 512: launcher foreground on its cream background.
      await _widget(
        tester,
        Container(
          color: const Color(0xFFF8F2EA),
          child: Image.file(
            File(
              'android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        const Size(512, 512),
        1,
        '$_out/icon_512.png',
      );

      // Feature graphics, 1024 × 500.
      await _widget(
        tester,
        _feature(
          'Your personal\nmetaphysics guide',
          'Numerology · Astrology · BaZi\nI Ching · Khmer Calendar',
        ),
        const Size(1024, 500),
        1,
        '$_out/feature_en.png',
      );
      await _widget(
        tester,
        _feature(
          'មគ្គុទ្ទេសក៍ជោគវាសនា\nផ្ទាល់ខ្លួនរបស់អ្នក',
          'លេខវិទ្យា · តារាសាស្ត្រ · ប៉ាជឺ\nអ៊ីជីង · ប្រតិទិនខ្មែរ',
        ),
        const Size(1024, 500),
        1,
        '$_out/feature_km.png',
      );
      await tester.pumpWidget(const SizedBox());
    }

    // Phone screenshots: Play 1080 × 1920, App Store 1320 × 2868.
    tester.view.physicalSize = ios
        ? const Size(1320, 2868)
        : const Size(1080, 1920);
    tester.view.devicePixelRatio = ios ? 3 : 2.625;
    final out = ios ? '$_out/ios' : _out;
    for (final lang in const ['en', 'km']) {
      await tester.runAsync(() async {
        await DatabaseService.instance.close().catchError((_) {});
        final path = await DatabaseService.instance.getDatabaseFilePath();
        await databaseFactory.deleteDatabase(path);
        await DatabaseService.instance.saveProfile(
          NumerologyProfile(
            id: 'sophea',
            fullName: 'Sophea Chan',
            birthDate: DateTime(1992, 5, 14),
            createdAt: DateTime(2026, 1, 1),
            birthMinutes: 8 * 60 + 30,
            isMale: false,
            utcOffsetMinutes: 420,
          ),
        );
        await DatabaseService.instance.setActiveProfileId('sophea');
        await NimitStore.setSetting('onboarded', '1');
        await NimitStore.setSetting('language', lang);
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const NumerologyApp());
      await _settle(tester);
      await _screen(tester, '$out/$lang/1_home.png');

      L10n.setLanguage(lang);
      var n = 2;
      for (final (label, name) in const [
        ('Numerology', 'numerology'),
        ('BaZi', 'bazi'),
        ('Khmer Metaphysics', 'khmer'),
        ('Astrology', 'astrology'),
        ('I Ching', 'iching'),
      ]) {
        final f = find.text(tr(label)).first;
        await tester.ensureVisible(f);
        await tester.tap(f);
        await _settle(tester);
        await _screen(tester, '$out/$lang/${n++}_$name.png');
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await _settle(tester, 6);
      }
      // The Guidance tab: today's guidance from every system.
      await tester.tap(find.text(tr('Guidance')).last);
      await _settle(tester);
      await _screen(tester, '$out/$lang/${n++}_guidance.png');
      await tester.tap(find.text(tr('Home')).last);
      await _settle(tester, 6);
    }
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 4);
  });
}
