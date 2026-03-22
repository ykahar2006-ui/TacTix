import 'package:flutter/material.dart';
import 'package:football_tactics/core/theme/app_theme.dart';

/// Paints a realistic football pitch with lines, penalty areas, center circle etc.
class FootballPitchPainter extends CustomPainter {
  final bool showGrid;

  const FootballPitchPainter({this.showGrid = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Background gradient (striped pitch) ──────────────────────────────────
    _drawPitchBackground(canvas, size);

    // ── Lines ────────────────────────────────────────────────────────────────
    final linePaint = Paint()
      ..color = AppTheme.pitchLine.withOpacity(0.85)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Outer border
    final border = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.03, h * 0.02, w * 0.94, h * 0.96),
      const Radius.circular(2),
    );
    canvas.drawRRect(border, linePaint);

    // Halfway line
    canvas.drawLine(
      Offset(w * 0.03, h * 0.5),
      Offset(w * 0.97, h * 0.5),
      linePaint,
    );

    // Center circle
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.14, linePaint);

    // Center spot
    final spotPaint = Paint()
      ..color = AppTheme.pitchLine.withOpacity(0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 3, spotPaint);

    // ── Top Penalty Area ────────────────────────────────────────────────────
    final penAreaW = w * 0.52;
    final penAreaH = h * 0.15;
    canvas.drawRect(
      Rect.fromLTWH((w - penAreaW) / 2, h * 0.02, penAreaW, penAreaH),
      linePaint,
    );

    // Top 6-yard box
    final sixYardW = w * 0.24;
    final sixYardH = h * 0.065;
    canvas.drawRect(
      Rect.fromLTWH((w - sixYardW) / 2, h * 0.02, sixYardW, sixYardH),
      linePaint,
    );

    // Top goal
    final goalW = w * 0.14;
    final goalH = h * 0.025;
    final goalPaint = Paint()
      ..color = AppTheme.pitchLine.withOpacity(0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
      Rect.fromLTWH((w - goalW) / 2, h * 0.02 - goalH, goalW, goalH),
      goalPaint,
    );

    // Top penalty arc
    final topArcRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.02 + penAreaH),
      width: w * 0.22,
      height: h * 0.09,
    );
    canvas.drawArc(topArcRect, 0.5, 2.14, false, linePaint);

    // Top penalty spot
    canvas.drawCircle(Offset(w * 0.5, h * 0.02 + h * 0.1), 3, spotPaint);

    // ── Bottom Penalty Area ──────────────────────────────────────────────────
    canvas.drawRect(
      Rect.fromLTWH(
        (w - penAreaW) / 2,
        h * 0.98 - penAreaH,
        penAreaW,
        penAreaH,
      ),
      linePaint,
    );

    // Bottom 6-yard box
    canvas.drawRect(
      Rect.fromLTWH(
        (w - sixYardW) / 2,
        h * 0.98 - sixYardH,
        sixYardW,
        sixYardH,
      ),
      linePaint,
    );

    // Bottom goal
    canvas.drawRect(
      Rect.fromLTWH((w - goalW) / 2, h * 0.98, goalW, goalH),
      goalPaint,
    );

    // Bottom penalty arc
    final btmArcRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.98 - penAreaH),
      width: w * 0.22,
      height: h * 0.09,
    );
    canvas.drawArc(btmArcRect, -0.5 - 2.14, 2.14, false, linePaint);

    // Bottom penalty spot
    canvas.drawCircle(Offset(w * 0.5, h * 0.98 - h * 0.1), 3, spotPaint);

    // ── Corner arcs ──────────────────────────────────────────────────────────
    final cornerPaint = Paint()
      ..color = AppTheme.pitchLine.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final cornerR = w * 0.035;
    // Top-left
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.03, h * 0.02), width: cornerR * 2, height: cornerR * 2),
      0, 1.57, false, cornerPaint,
    );
    // Top-right
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.97, h * 0.02), width: cornerR * 2, height: cornerR * 2),
      1.57, 1.57, false, cornerPaint,
    );
    // Bottom-left
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.03, h * 0.98), width: cornerR * 2, height: cornerR * 2),
      -1.57, 1.57, false, cornerPaint,
    );
    // Bottom-right
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.97, h * 0.98), width: cornerR * 2, height: cornerR * 2),
      3.14, 1.57, false, cornerPaint,
    );

    if (showGrid) _drawGrid(canvas, size);
  }

  void _drawPitchBackground(Canvas canvas, Size size) {
    // Alternating grass stripes
    const stripeCount = 10;
    final stripeH = size.height / stripeCount;
    for (int i = 0; i < stripeCount; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? AppTheme.pitchGreen
            : AppTheme.pitchGreenLight
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeH, size.width, stripeH),
        paint,
      );
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.5;
    const gridSize = 50.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
