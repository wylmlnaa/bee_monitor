import 'package:flutter/material.dart';

import 'bee_painters.dart';

/// Lebah-lebah diam (gambar saja, tanpa animasi) di posisi tetap.
/// Untuk lebah bergerak, pakai FlyingBees.
class StaticBees extends StatelessWidget {
  final List<BeeSpec> bees;
  const StaticBees({super.key, required this.bees});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: BeesPainter(const AlwaysStoppedAnimation<double>(0.0), bees),
        ),
      ),
    );
  }
}