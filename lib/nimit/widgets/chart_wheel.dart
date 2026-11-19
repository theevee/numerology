import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/astrology_service.dart';
import '../theme.dart';

Color elementColor(String element) => switch (element) {
  'Fire' => NimitColors.fire,
  'Earth' => NimitColors.earth,
  'Air' => NimitColors.violet,
  _ => NimitColors.water,
};

/// Zodiac wheel with planets and aspect lines. Aries sits at the left and
/// signs run counter-clockwise, like a traditional chart.
class ChartWheel extends StatelessWidget {
  final List<PlanetPosition> planets;
  final List<Aspect> aspects;

  const ChartWheel({super.key, required this.planets, required this.aspects});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(painter: _WheelPainter(planets, aspects)),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<PlanetPosition> planets;
  final List<Aspect> aspects;
  _WheelPainter(this.planets, this.aspects);

  Offset _at(Offset c, double r, double lon) {
    final a = lon * math.pi / 180;
    return Offset(c.dx - r * math.cos(a), c.dy + r * math.sin(a));
  }

  void _text(Canvas canvas, String s, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2 - 2;
    final ringInner = outer * 0.80;
    final inner = outer * 0.56;

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = NimitColors.gold.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    canvas.drawCircle(c, outer, Paint()..color = const Color(0xFFFFFBF4));
    canvas.drawCircle(c, outer, line);
    canvas.drawCircle(c, ringInner, line);
    canvas.drawCircle(
      c,
      inner,
      line..color = NimitColors.gold.withValues(alpha: 0.35),
    );

    // Sign divisions and glyphs
    for (int i = 0; i < 12; i++) {
      final lon = i * 30.0;
      canvas.drawLine(
        _at(c, ringInner, lon),
        _at(c, outer, lon),
        line..color = NimitColors.gold.withValues(alpha: 0.5),
      );
      canvas.drawLine(
        _at(c, inner, lon),
        _at(c, ringInner, lon),
        Paint()
          ..color = NimitColors.gold.withValues(alpha: 0.15)
          ..strokeWidth = 1,
      );
      final sign = AstrologyService.signs[i];
      _text(
        canvas,
        sign.symbol,
        _at(c, (outer + ringInner) / 2, lon + 15),
        TextStyle(
          fontSize: outer * 0.11,
          color: elementColor(sign.element),
          fontFamilyFallback: const ['Apple Symbols', 'Noto Sans Symbols'],
        ),
      );
    }
    // Degree ticks
    for (int d = 0; d < 360; d += 5) {
      final len = d % 30 == 0 ? 0 : (d % 10 == 0 ? 5.0 : 3.0);
      if (len == 0) continue;
      canvas.drawLine(
        _at(c, ringInner, d.toDouble()),
        _at(c, ringInner - len, d.toDouble()),
        Paint()
          ..color = NimitColors.gold.withValues(alpha: 0.4)
          ..strokeWidth = 0.8,
      );
    }

    // Aspect lines
    for (final a in aspects) {
      if (a.angle == 0) continue;
      canvas.drawLine(
        _at(c, inner - 4, a.a.longitude),
        _at(c, inner - 4, a.b.longitude),
        Paint()
          ..color = (a.harmonious ? NimitColors.water : NimitColors.fire)
              .withValues(alpha: 0.55)
          ..strokeWidth = 1.1,
      );
    }

    // Planets, nudged inward when crowded
    final sorted = [...planets]
      ..sort((a, b) => a.longitude.compareTo(b.longitude));
    double? prevLon;
    int stack = 0;
    for (final p in sorted) {
      if (prevLon != null && (p.longitude - prevLon).abs() < 9) {
        stack++;
      } else {
        stack = 0;
      }
      prevLon = p.longitude;
      final r = (ringInner + inner) / 2 - stack * outer * 0.09;
      final pos = _at(c, r, p.longitude);
      canvas.drawCircle(
        _at(c, inner - 4, p.longitude),
        2.4,
        Paint()..color = NimitColors.goldDeep,
      );
      _text(
        canvas,
        p.symbol,
        pos,
        TextStyle(
          fontSize: outer * 0.105,
          color: NimitColors.ink,
          fontFamilyFallback: const ['Apple Symbols', 'Noto Sans Symbols'],
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) =>
      old.planets != planets || old.aspects != aspects;
}
