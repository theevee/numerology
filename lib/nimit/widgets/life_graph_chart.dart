import 'package:flutter/material.dart';
import '../services/life_graph_service.dart';
import '../theme.dart';

/// Line chart of the Napoleon life graph: one point per 12-year period,
/// levels 0–9, with zero points in red and the current period highlighted.
class LifeGraphChart extends StatelessWidget {
  final LifeGraph graph;
  final int currentYear;

  const LifeGraphChart({
    super.key,
    required this.graph,
    required this.currentYear,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _GraphPainter(graph, currentYear),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final LifeGraph graph;
  final int currentYear;
  _GraphPainter(this.graph, this.currentYear);

  void _text(
    Canvas c,
    String s,
    Offset at,
    TextStyle style, {
    bool center = true,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 22.0, bottom = 34.0, top = 10.0;
    final plot = Rect.fromLTRB(left, top, size.width - 6, size.height - bottom);
    final n = graph.periods.length;
    double x(int i) => n == 1
        ? plot.center.dx
        : plot.left + 12 + i * (plot.width - 24) / (n - 1);
    double y(int level) => plot.bottom - level / 9 * plot.height;

    const muted = TextStyle(fontSize: 10, color: NimitColors.inkMuted);

    // Grid
    for (final lvl in [0, 3, 6, 9]) {
      canvas.drawLine(
        Offset(plot.left, y(lvl)),
        Offset(plot.right, y(lvl)),
        Paint()
          ..color = (lvl == 0 ? NimitColors.fire : NimitColors.border)
              .withValues(alpha: lvl == 0 ? 0.35 : 1)
          ..strokeWidth = 1,
      );
      _text(canvas, '$lvl', Offset(8, y(lvl)), muted);
    }

    // Current period band
    for (int i = 0; i < n; i++) {
      if (graph.periods[i].containsYear(currentYear)) {
        final w = n == 1 ? 40.0 : (plot.width - 24) / (n - 1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x(i), plot.center.dy),
              width: w * 0.7,
              height: plot.height + 8,
            ),
            const Radius.circular(8),
          ),
          Paint()..color = NimitColors.goldWash,
        );
        _text(
          canvas,
          'now',
          Offset(x(i), plot.top - 2),
          const TextStyle(fontSize: 9, color: NimitColors.goldDeep),
        );
      }
    }

    // Area + line
    final line = Path();
    final area = Path()..moveTo(x(0), plot.bottom);
    for (int i = 0; i < n; i++) {
      final p = Offset(x(i), y(graph.periods[i].level));
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(x(n - 1), plot.bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NimitColors.gold.withValues(alpha: 0.28),
            NimitColors.gold.withValues(alpha: 0.02),
          ],
        ).createShader(plot),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..color = NimitColors.goldDeep,
    );

    // Points + labels
    for (int i = 0; i < n; i++) {
      final p = graph.periods[i];
      final pt = Offset(x(i), y(p.level));
      final zero = p.level == 0;
      canvas.drawCircle(
        pt,
        zero ? 6 : 5,
        Paint()..color = zero ? NimitColors.fire : NimitColors.card,
      );
      canvas.drawCircle(
        pt,
        zero ? 6 : 5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = zero ? NimitColors.fire : NimitColors.goldDeep,
      );
      _text(
        canvas,
        '${p.level}',
        pt + Offset(0, p.level >= 8 ? 14 : -14),
        TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: zero ? NimitColors.fire : NimitColors.ink,
        ),
      );
      _text(canvas, '${p.startYear}', Offset(pt.dx, plot.bottom + 12), muted);
      _text(
        canvas,
        'age ${p.startAge}',
        Offset(pt.dx, plot.bottom + 25),
        muted.copyWith(fontSize: 9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter old) =>
      old.graph != graph || old.currentYear != currentYear;
}
