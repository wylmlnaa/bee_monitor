import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

const double kBeeHeaderHeight = 164;

/// Bagian atas halaman auth untuk layar mobile: bersih, alami, tanpa animasi.
class BeeHeader extends StatelessWidget {
  final String subtitle;
  final bool compact;

  const BeeHeader({
    super.key,
    this.subtitle = 'Pantau sarang lebah Anda',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: compact ? 132 : kBeeHeaderHeight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: compact ? 48 : 56,
            height: compact ? 48 : 56,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withAlpha(55)),
            ),
            child: Icon(
              Icons.hive_rounded,
              size: compact ? 26 : 30,
              color: BeeColors.beeYellow,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bee Monitor',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withAlpha(210),
            ),
          ),
        ],
      ),
    );
  }
}
