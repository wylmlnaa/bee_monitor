import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/bee_colors.dart';

// ---------------------------------------------------------------------------
// Latar sarang lebah (heksagon lembut di atas gradasi madu)
// ---------------------------------------------------------------------------
class CombPainter extends CustomPainter {
  const CombPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const r = 30.0;
    final w = math.sqrt(3) * r;
    const rowH = 1.5 * r;
    final fill = Paint()..color = const Color(0x28FFF8DC);
    final line = Paint()
      ..color = const Color(0x30FFF8DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final rows = (size.height / rowH).ceil() + 2;
    final cols = (size.width / w).ceil() + 2;
    for (var row = -1; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        final cx = col * w + (row.isOdd ? w / 2 : 0);
        final cy = row * rowH;
        final path = _hexPath(Offset(cx, cy), r - 2.5);
        final h = (row * 7 + col * 13 + row * col).abs() % 9;
        canvas.drawPath(path, h < 2 ? fill : line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path _hexPath(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 6; i++) {
    final a = (60 * i - 30) * math.pi / 180;
    final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
    if (i == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  return p..close();
}

// ---------------------------------------------------------------------------
// Logo: heksagon cokelat gelap dengan bingkai emas lembut dan lebah
// ---------------------------------------------------------------------------
class LogoPainter extends CustomPainter {
  const LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final hex = _hexPath(c, r);

    canvas.drawShadow(hex, const Color(0x66281908), 8, false);
    canvas.drawPath(hex, Paint()..color = BeeColors.brownDark);
    canvas.drawPath(
      _hexPath(c, r - 3),
      Paint()
        ..color = BeeColors.beeYellow.withAlpha(65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    canvas.save();
    canvas.translate(c.dx - 1, c.dy + 4);
    drawBee(canvas, 46, 0.6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Lebah-lebah yang terbang membentuk pola angka delapan
// ---------------------------------------------------------------------------
class BeeSpec {
  final double cx, cy; // posisi pusat (pecahan lebar/tinggi area)
  final double ax, ay; // jangkauan gerak (px)
  final double size;
  final double phase;
  final int speed;
  const BeeSpec(
      this.cx, this.cy, this.ax, this.ay, this.size, this.phase, this.speed);
}

/// Ubah daftar ini untuk menambah/mengurangi lebah.
const beeSwarm = <BeeSpec>[
  BeeSpec(0.17, 0.30, 26, 14, 36, 0.0, 1),
  BeeSpec(0.84, 0.20, 22, 12, 28, 2.1, 1),
  BeeSpec(0.80, 0.80, 28, 10, 22, 4.0, 2),
  BeeSpec(0.12, 0.82, 20, 12, 18, 1.0, 1),
];

class BeesPainter extends CustomPainter {
  final Animation<double> t;
  final List<BeeSpec> bees;
  BeesPainter(this.t, [this.bees = beeSwarm]) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final a = t.value * 2 * math.pi;
    for (final b in bees) {
      final u = a * b.speed + b.phase;
      final x = b.cx * size.width + b.ax * math.sin(u);
      final y = b.cy * size.height + b.ay * math.sin(2 * u);
      final movingRight = math.cos(u) > 0;
      final flap = math.sin(t.value * 2 * math.pi * 60 + b.phase);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(0.12 * math.sin(2 * u) * (movingRight ? 1 : -1));
      drawBee(canvas, b.size, flap, faceRight: movingRight);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BeesPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Gambar satu lebah (menghadap kiri secara default)
// ---------------------------------------------------------------------------
void drawBee(Canvas canvas, double size, double flap,
    {bool faceRight = false}) {
  final s = size / 40;
  canvas.save();
  if (faceRight) canvas.scale(-1, 1);

  final line = Paint()
    ..color = BeeColors.brown
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2 * s
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final brownFill = Paint()..color = BeeColors.brown;

  // Sayap
  final wingFill = Paint()..color = const Color(0xE6FFFFFF);
  final wingLine = Paint()
    ..color = BeeColors.brown
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4 * s;
  final k = 0.5 + 0.5 * flap.abs();
  const wings = [
    [-3.0, -0.5],
    [6.0, 0.4],
  ];
  for (final w in wings) {
    canvas.save();
    canvas.translate(w[0] * s, -6 * s);
    canvas.rotate(w[1]);
    canvas.scale(1, k);
    final r = Rect.fromCenter(
        center: Offset(0, -10 * s), width: 14 * s, height: 20 * s);
    canvas.drawOval(r, wingFill);
    canvas.drawOval(r, wingLine);
    canvas.restore();
  }

  // Badan + garis
  final body =
      Rect.fromCenter(center: Offset(2 * s, 0), width: 32 * s, height: 22 * s);
  canvas.drawOval(body, Paint()..color = BeeColors.beeYellow);
  canvas.save();
  canvas.clipPath(Path()..addOval(body));
  canvas.drawRect(Rect.fromLTWH(-1 * s, -12 * s, 5 * s, 24 * s), brownFill);
  canvas.drawRect(Rect.fromLTWH(9 * s, -12 * s, 5 * s, 24 * s), brownFill);
  canvas.restore();
  canvas.drawOval(body, line);

  // Sengat
  final sting = Path()
    ..moveTo(18 * s, -2.5 * s)
    ..lineTo(24 * s, 0)
    ..lineTo(18 * s, 2.5 * s)
    ..close();
  canvas.drawPath(sting, brownFill);

  // Kepala
  canvas.drawCircle(Offset(-14 * s, 1 * s), 7 * s, brownFill);
  canvas.drawCircle(
      Offset(-16 * s, -0.5 * s), 2 * s, Paint()..color = Colors.white);

  // Antena
  canvas.drawLine(Offset(-16 * s, -5 * s), Offset(-21 * s, -12 * s), line);
  canvas.drawLine(Offset(-12 * s, -6 * s), Offset(-14 * s, -13 * s), line);
  canvas.drawCircle(Offset(-21 * s, -12 * s), 1.6 * s, brownFill);
  canvas.drawCircle(Offset(-14 * s, -13 * s), 1.6 * s, brownFill);

  canvas.restore();
}

/// Satu lebah diam di tengah area (untuk ilustrasi, mis. tampilan kosong).
class StaticBeePainter extends CustomPainter {
  final double beeSize;
  const StaticBeePainter(this.beeSize);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    drawBee(canvas, beeSize, 0.6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StaticBeePainter oldDelegate) =>
      oldDelegate.beeSize != beeSize;
}