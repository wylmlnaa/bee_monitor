import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Panel gambar sarang lebah dan madu alami (statis, tanpa animasi atau teks).
class BeehiveHoneyPanel extends StatelessWidget {
  final bool showBack;
  const BeehiveHoneyPanel({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF152E22),
            BeeColors.forestDark,
            BeeColors.forest,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _BeehiveHoneyPainter()),
          if (showBack)
            const SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: BeeBackButton(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BeehiveHoneyPainter extends CustomPainter {
  const _BeehiveHoneyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.52;
    final unit = math.min(w, h);

    // Cahaya hangat lembut di belakang sarang
    final glowRect =
        Rect.fromCircle(center: Offset(cx, cy - unit * 0.04), radius: unit * 0.44);
    canvas.drawCircle(
      Offset(cx, cy - unit * 0.04),
      unit * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x38F3C24F),
            const Color(0x14D6931E),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(glowRect),
    );

    // Siluet dedaunan alami di latar belakang
    _drawLeafCluster(canvas, size, unit);

    // Klaster sel sarang lebah heksagonal & tetesan madu di kanan atas
    _drawHoneycombCluster(
      canvas,
      Offset(cx + unit * 0.16, cy - unit * 0.22),
      unit * 0.052,
    );

    // Dahan kayu tempat sarang lebah berada
    final branchY = cy + unit * 0.25;
    final branchPaint = Paint()
      ..color = const Color(0xFF3E2D1E)
      ..style = PaintingStyle.fill;
    final branch = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, branchY),
        width: unit * 0.56,
        height: unit * 0.036,
      ),
      Radius.circular(unit * 0.018),
    );
    canvas.drawRRect(branch, branchPaint);

    // Bayangan lembut di atas alas kayu
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, branchY - unit * 0.012),
        width: unit * 0.36,
        height: unit * 0.032,
      ),
      Paint()..color = const Color(0x450C1C14),
    );

    // Sarang lebah alami bertumpuk dengan gradasi madu hangat
    _drawNaturalBeehive(canvas, Offset(cx, branchY - unit * 0.016), unit * 0.44);
  }

  void _drawLeafCluster(Canvas canvas, Size size, double unit) {
    final leafLight = Paint()..color = const Color(0x283A6B52);
    final leafSoft = Paint()..color = const Color(0x1E548C6E);

    void leaf(Offset origin, double angle, double len, double wid, Paint p) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.5, -wid, len, 0)
        ..quadraticBezierTo(len * 0.5, wid, 0, 0)
        ..close();
      canvas.drawPath(path, p);
      canvas.restore();
    }

    // Sudut kiri bawah
    leaf(Offset(-unit * 0.04, size.height * 0.88), -0.7, unit * 0.36,
        unit * 0.09, leafLight);
    leaf(Offset(unit * 0.02, size.height * 0.94), -0.35, unit * 0.32,
        unit * 0.08, leafSoft);
    // Sudut kanan atas
    leaf(Offset(size.width * 1.02, size.height * 0.14), 2.5, unit * 0.34,
        unit * 0.085, leafLight);
    leaf(Offset(size.width * 0.95, size.height * 0.05), 2.1, unit * 0.28,
        unit * 0.075, leafSoft);
  }

  void _drawHoneycombCluster(Canvas canvas, Offset origin, double r) {
    final offsets = <Offset>[
      const Offset(0, 0),
      Offset(math.sqrt(3) * r, 0),
      Offset(math.sqrt(3) * r * 0.5, 1.5 * r),
      Offset(-math.sqrt(3) * r * 0.5, 1.5 * r),
      Offset(math.sqrt(3) * r * 1.5, 1.5 * r),
      Offset(0, 3.0 * r),
      Offset(math.sqrt(3) * r, 3.0 * r),
    ];

    final rimPaint = Paint()
      ..color = const Color(0xFFE6AC34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.14
      ..strokeJoin = StrokeJoin.round;

    for (var i = 0; i < offsets.length; i++) {
      final c = origin + offsets[i];
      final hex = _hexPath(c, r * 0.92);
      final fillRect = Rect.fromCircle(center: c, radius: r);
      canvas.drawPath(
        hex,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: i.isEven
                ? const [Color(0xFFF7D56E), Color(0xFFD6931E)]
                : const [Color(0xFFEAB33B), Color(0xFFB87410)],
          ).createShader(fillRect),
      );
      canvas.drawPath(hex, rimPaint);
    }

    // Tetesan madu keemasan menetes dari sel terbawah
    _drawHoneyDrop(
      canvas,
      origin + Offset(math.sqrt(3) * r * 0.5, 3.55 * r),
      r * 0.42,
      r * 1.55,
    );
    _drawHoneyDrop(
      canvas,
      origin + Offset(math.sqrt(3) * r * 1.35, 2.25 * r),
      r * 0.32,
      r * 1.15,
    );
  }

  void _drawHoneyDrop(
      Canvas canvas, Offset topCenter, double radius, double length) {
    final p = Path()
      ..moveTo(topCenter.dx - radius * 0.55, topCenter.dy)
      ..quadraticBezierTo(
        topCenter.dx - radius * 0.25,
        topCenter.dy + length * 0.48,
        topCenter.dx - radius,
        topCenter.dy + length * 0.72,
      )
      ..arcToPoint(
        Offset(topCenter.dx + radius, topCenter.dy + length * 0.72),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..quadraticBezierTo(
        topCenter.dx + radius * 0.25,
        topCenter.dy + length * 0.48,
        topCenter.dx + radius * 0.55,
        topCenter.dy,
      )
      ..close();

    final bounds = Rect.fromLTWH(topCenter.dx - radius, topCenter.dy,
        radius * 2, length + radius);
    canvas.drawPath(
      p,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6CC5A), Color(0xFFD18611)],
        ).createShader(bounds),
    );
    // Kilau madu lembut
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(topCenter.dx - radius * 0.32,
            topCenter.dy + length * 0.72),
        width: radius * 0.35,
        height: radius * 0.55,
      ),
      Paint()..color = const Color(0x88FFF6D6),
    );
  }

  void _drawNaturalBeehive(Canvas canvas, Offset bottomCenter, double size) {
    // 5 lapisan sarang madu alami dari bawah ke atas
    const widths = [0.76, 0.92, 0.88, 0.72, 0.48];
    const heights = [0.21, 0.22, 0.21, 0.19, 0.17];
    final totalH = size;

    var curBottom = bottomCenter.dy;
    for (var i = 0; i < widths.length; i++) {
      final tierW = size * widths[i];
      final tierH = totalH * heights[i];
      final rect = Rect.fromLTWH(
        bottomCenter.dx - tierW / 2,
        curBottom - tierH,
        tierW,
        tierH,
      );
      final rrect =
          RRect.fromRectAndRadius(rect, Radius.circular(tierH * 0.48));

      final cLight = i.isEven
          ? const Color(0xFFF4CA5A)
          : const Color(0xFFE7B039);
      final cDark = i.isEven
          ? const Color(0xFFC98517)
          : const Color(0xFFB3700E);

      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cLight, cDark],
          ).createShader(rect),
      );

      // Highlight tipis di sisi atas tiap cincin
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left + tierW * 0.12, rect.top + tierH * 0.16,
              tierW * 0.76, tierH * 0.16),
          Radius.circular(tierH * 0.1),
        ),
        Paint()..color = const Color(0x45FFF7D9),
      );

      // Pintu masuk sarang pada lapisan kedua dari bawah
      if (i == 1) {
        final doorW = size * 0.17;
        final doorH = tierH * 0.72;
        final door = RRect.fromRectAndCorners(
          Rect.fromCenter(
            center: Offset(bottomCenter.dx, curBottom - doorH * 0.48),
            width: doorW,
            height: doorH,
          ),
          topLeft: Radius.circular(doorW * 0.5),
          topRight: Radius.circular(doorW * 0.5),
          bottomLeft: Radius.circular(doorW * 0.16),
          bottomRight: Radius.circular(doorW * 0.16),
        );
        canvas.drawRRect(door, Paint()..color = const Color(0xFF281D12));
      }

      curBottom -= tierH * 0.84;
    }

    // Tetesan madu kecil di tepi pintu masuk sarang
    _drawHoneyDrop(
      canvas,
      Offset(bottomCenter.dx + size * 0.24, bottomCenter.dy - totalH * 0.24),
      size * 0.022,
      size * 0.085,
    );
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
