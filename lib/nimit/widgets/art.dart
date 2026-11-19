import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../theme.dart';

/// The full Nimit logo: lotus, Khmer name and NIMIT wordmark.
class NimitLogo extends StatelessWidget {
  final double height;
  const NimitLogo({super.key, this.height = 240});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Nimit',
    );
  }
}

/// The lotus from the Nimit logo, without the lettering.
class NimitMark extends StatelessWidget {
  final double size;
  final double opacity;
  const NimitMark({super.key, this.size = 56, this.opacity = 1});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Image.asset(
        'assets/images/logo_mark.png',
        width: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Outline lotus mark used as the Nimit logo.
class LotusMark extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const LotusMark({
    super.key,
    this.size = 64,
    this.color = NimitColors.gold,
    this.strokeWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.82,
      child: CustomPaint(painter: _LotusPainter(color, strokeWidth)),
    );
  }
}

class _LotusPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  _LotusPainter(this.color, this.strokeWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final base = Offset(w / 2, h * 0.92);

    // Centre petal
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(w * 0.30, h * 0.62, w * 0.36, h * 0.25, w / 2, h * 0.04)
        ..cubicTo(w * 0.64, h * 0.25, w * 0.70, h * 0.62, base.dx, base.dy),
      p,
    );
    // Inner side petals
    for (final s in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..cubicTo(
            w / 2 + s * w * 0.06,
            h * 0.55,
            w / 2 + s * w * 0.18,
            h * 0.30,
            w / 2 + s * w * 0.33,
            h * 0.20,
          )
          ..cubicTo(
            w / 2 + s * w * 0.36,
            h * 0.48,
            w / 2 + s * w * 0.26,
            h * 0.78,
            base.dx,
            base.dy,
          ),
        p,
      );
      // Outer petals
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..cubicTo(
            w / 2 + s * w * 0.22,
            h * 0.86,
            w / 2 + s * w * 0.40,
            h * 0.62,
            w / 2 + s * w * 0.49,
            h * 0.42,
          )
          ..cubicTo(
            w / 2 + s * w * 0.47,
            h * 0.72,
            w / 2 + s * w * 0.30,
            h * 0.92,
            base.dx,
            base.dy,
          ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LotusPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// The NIMIT wordmark with the Khmer subtitle.
class NimitWordmark extends StatelessWidget {
  final Color color;
  final double scale;
  final bool showLotus;

  const NimitWordmark({
    super.key,
    this.color = NimitColors.ink,
    this.scale = 1,
    this.showLotus = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLotus) ...[
          LotusMark(size: 64 * scale, color: NimitColors.gold),
          SizedBox(height: 14 * scale),
        ],
        Text(
          'NIMIT',
          style: NimitText.brand.copyWith(
            color: color,
            fontSize: 38 * scale,
            letterSpacing: 10 * scale,
          ),
        ),
        SizedBox(height: 4 * scale),
        Text(
          'និមិត្ត',
          style: TextStyle(
            color: color,
            fontSize: 24 * scale,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

enum SceneMood { dawn, night, mist }

/// Painted landscape: sky, glowing sun, Angkor-style temple, palms, water.
class TempleScene extends StatelessWidget {
  final SceneMood mood;
  final double templeScale;
  final bool showWater;
  final bool showTemple;

  const TempleScene({
    super.key,
    this.mood = SceneMood.dawn,
    this.templeScale = 1,
    this.showWater = true,
    this.showTemple = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: CustomPaint(
        painter: _TemplePainter(mood, templeScale, showWater, showTemple),
        size: Size.infinite,
      ),
    );
  }
}

class _TemplePainter extends CustomPainter {
  final SceneMood mood;
  final double templeScale;
  final bool showWater;
  final bool showTemple;

  _TemplePainter(this.mood, this.templeScale, this.showWater, this.showTemple);

  List<Color> get _sky => switch (mood) {
    SceneMood.dawn => const [
      Color(0xFFF7EDE2),
      Color(0xFFF2DCC4),
      Color(0xFFE9C9A6),
    ],
    SceneMood.night => const [
      Color(0xFF16222B),
      Color(0xFF2A3A40),
      Color(0xFF6B6650),
    ],
    SceneMood.mist => const [
      Color(0xFFF5EFE6),
      Color(0xFFE8E3D6),
      Color(0xFFD9D6C6),
    ],
  };

  Color get _silhouette => switch (mood) {
    SceneMood.dawn => const Color(0xFFB79377).withValues(alpha: 0.75),
    SceneMood.night => const Color(0xFF0E1418),
    SceneMood.mist => const Color(0xFF8E9A8E).withValues(alpha: 0.55),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = showWater ? h * 0.72 : h * 0.96;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
        ).createShader(rect),
    );

    // Sun glow
    final sunCenter = Offset(w * 0.5, horizon - h * 0.12);
    canvas.drawCircle(
      sunCenter,
      w * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (mood == SceneMood.night
                    ? const Color(0xFFE9C88A)
                    : const Color(0xFFFFF4DF))
                .withValues(alpha: mood == SceneMood.night ? 0.55 : 0.9),
            (mood == SceneMood.night
                    ? const Color(0xFFE9C88A)
                    : const Color(0xFFFFF4DF))
                .withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.55)),
    );

    // Distant hills
    final hill = Paint()..color = _silhouette.withValues(alpha: 0.25);
    final hills = Path()..moveTo(0, horizon);
    for (double x = 0; x <= w; x += w / 24) {
      hills.lineTo(
        x,
        horizon - h * 0.05 - math.sin(x / w * math.pi * 3) * h * 0.02,
      );
    }
    hills
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(hills, hill);

    final ink = Paint()..color = _silhouette;
    if (showTemple) _drawTemple(canvas, Offset(w / 2, horizon), w, ink);
    _drawPalm(canvas, Offset(w * 0.08, horizon), h * 0.22, ink);
    _drawPalm(canvas, Offset(w * 0.17, horizon), h * 0.16, ink);
    _drawPalm(canvas, Offset(w * 0.88, horizon), h * 0.20, ink);
    _drawPalm(canvas, Offset(w * 0.95, horizon), h * 0.14, ink);

    // Ground line
    canvas.drawRect(Rect.fromLTWH(0, horizon - 2, w, 3), ink);

    if (showWater) {
      final water = Rect.fromLTWH(0, horizon, w, h - horizon);
      canvas.drawRect(
        water,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _sky.last.withValues(alpha: 0.95),
              _sky.first.withValues(alpha: 0.9),
            ],
          ).createShader(water),
      );
      // Reflection
      canvas.save();
      canvas.translate(0, horizon * 2);
      canvas.scale(1, -1);
      final refl = Paint()..color = _silhouette.withValues(alpha: 0.18);
      if (showTemple) _drawTemple(canvas, Offset(w / 2, horizon), w, refl);
      canvas.restore();
      // Shimmer lines
      final shimmer = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1;
      final rnd = math.Random(7);
      for (int i = 0; i < 18; i++) {
        final y = horizon + 6 + rnd.nextDouble() * (h - horizon - 8);
        final x = w * 0.25 + rnd.nextDouble() * w * 0.5;
        final len = 8 + rnd.nextDouble() * 30;
        canvas.drawLine(Offset(x, y), Offset(x + len, y), shimmer);
      }
    }
  }

  void _drawTemple(Canvas canvas, Offset base, double w, Paint paint) {
    final s = w / 400 * templeScale;
    // Terraces
    for (int i = 0; i < 3; i++) {
      final tw = (260 - i * 50) * s;
      final th = 10 * s;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(base.dx, base.dy - th * (i + 0.5)),
          width: tw,
          height: th,
        ),
        paint,
      );
    }
    final top = base.dy - 30 * s;
    _tower(
      canvas,
      Offset(base.dx - 95 * s, top + 6 * s),
      26 * s,
      62 * s,
      paint,
    );
    _tower(
      canvas,
      Offset(base.dx + 95 * s, top + 6 * s),
      26 * s,
      62 * s,
      paint,
    );
    _tower(canvas, Offset(base.dx - 50 * s, top), 32 * s, 82 * s, paint);
    _tower(canvas, Offset(base.dx + 50 * s, top), 32 * s, 82 * s, paint);
    _tower(canvas, Offset(base.dx, top), 40 * s, 112 * s, paint);
  }

  /// A stepped, beehive-shaped prasat tower.
  void _tower(
    Canvas canvas,
    Offset base,
    double width,
    double height,
    Paint paint,
  ) {
    const tiers = 6;
    final path = Path()..moveTo(base.dx - width / 2, base.dy);
    for (int i = 0; i < tiers; i++) {
      final t = i / tiers;
      final tierW = width * (1 - t * 0.75) / 2;
      final y = base.dy - height * (t * 0.9);
      final nextY = base.dy - height * ((i + 1) / tiers * 0.9);
      path
        ..lineTo(base.dx - tierW, y)
        ..lineTo(base.dx - tierW * 0.9, nextY);
    }
    path.lineTo(base.dx, base.dy - height);
    for (int i = tiers - 1; i >= 0; i--) {
      final t = i / tiers;
      final tierW = width * (1 - t * 0.75) / 2;
      final y = base.dy - height * (t * 0.9);
      final nextY = base.dy - height * ((i + 1) / tiers * 0.9);
      path
        ..lineTo(base.dx + tierW * 0.9, nextY)
        ..lineTo(base.dx + tierW, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawPalm(Canvas canvas, Offset base, double height, Paint paint) {
    final trunk = Paint()
      ..color = paint.color
      ..strokeWidth = height * 0.035
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final top = Offset(base.dx + height * 0.06, base.dy - height);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          base.dx + height * 0.1,
          base.dy - height * 0.5,
          top.dx,
          top.dy,
        ),
      trunk,
    );
    final frond = Paint()
      ..color = paint.color
      ..strokeWidth = height * 0.03
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 9; i++) {
      final a = -math.pi + i * math.pi / 8;
      final len = height * 0.32;
      final end =
          top + Offset(math.cos(a) * len, math.sin(a) * len * 0.6 + len * 0.25);
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(
            top.dx + math.cos(a) * len * 0.6,
            top.dy + math.sin(a) * len * 0.6 - len * 0.15,
            end.dx,
            end.dy,
          ),
        frond,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TemplePainter old) =>
      old.mood != mood || old.templeScale != templeScale;
}

/// A soft, glowing lotus bloom (the splash centrepiece).
class GlowingLotus extends StatelessWidget {
  final double size;
  const GlowingLotus({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.6,
      child: CustomPaint(painter: _GlowingLotusPainter()),
    );
  }
}

class _GlowingLotusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final base = Offset(w / 2, h * 0.9);
    canvas.drawCircle(
      Offset(w / 2, h * 0.6),
      w * 0.6,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFFFE2A8).withValues(alpha: 0.55),
                const Color(0xFFFFE2A8).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(w / 2, h * 0.6), radius: w * 0.6),
            ),
    );
    void petal(double angle, double len, double width, Color c) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..cubicTo(-width, -len * 0.4, -width * 0.5, -len * 0.85, 0, -len)
        ..cubicTo(width * 0.5, -len * 0.85, width, -len * 0.4, 0, 0);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [c, const Color(0xFFFFF6E2)],
          ).createShader(Rect.fromLTWH(-width, -len, width * 2, len)),
      );
      canvas.restore();
    }

    const deep = Color(0xFFE2A85A);
    const mid = Color(0xFFF0C27E);
    for (final a in [-1.25, 1.25]) {
      petal(a, h * 0.55, w * 0.10, deep);
    }
    for (final a in [-0.85, 0.85]) {
      petal(a, h * 0.70, w * 0.11, deep);
    }
    for (final a in [-0.45, 0.45]) {
      petal(a, h * 0.82, w * 0.12, mid);
    }
    petal(0, h * 0.9, w * 0.12, mid);
    // Lily pad ripple
    canvas.drawOval(
      Rect.fromCenter(center: base, width: w * 0.9, height: h * 0.12),
      Paint()..color = const Color(0xFF2B3A33).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
