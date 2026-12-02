import 'package:flutter/material.dart';

import '../theme/bee_colors.dart';

/// Gambar sarang lebah (beehive) bertumpuk, flat tanpa gradasi.
class BeehivePainter extends CustomPainter {
  const BeehivePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = BeeColors.brown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final brown = Paint()..color = BeeColors.brown;
    final fills = [
      Paint()..color = BeeColors.beeYellow,
      Paint()..color = const Color(0xFFFFE795),
    ];

    // Alas
    final base = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.03, h * 0.91, w * 0.97, h),
      const Radius.circular(5),
    );
    canvas.drawRRect(base, brown);

    // Susunan cincin dari bawah ke atas
    const widths = [0.88, 0.80, 0.68, 0.52];
    final bh = h * 0.2;
    final bottom = h * 0.93;
    for (var i = 0; i < widths.length; i++) {
      final bw = w * widths[i];
      final top = bottom - (i + 1) * bh;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH((w - bw) / 2, top, bw, bh),
        Radius.circular(bh * 0.45),
      );
      canvas.drawRRect(rect, fills[i % 2]);
      canvas.drawRRect(rect, outline);

      // Pintu masuk lebah di cincin paling bawah
      if (i == 0) {
        final door = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(w / 2, bottom - bh * 0.38),
              width: w * 0.2,
              height: bh * 0.5),
          Radius.circular(bh * 0.25),
        );
        canvas.drawRRect(door, brown);
      }
    }

    // Kenop di puncak
    final topY = bottom - widths.length * bh;
    canvas.drawCircle(Offset(w / 2, topY - w * 0.02), w * 0.055, brown);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}