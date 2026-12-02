import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

/// Kartu metrik modern (suhu, kelembapan, berat) dengan warna aksen semantik.
class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color accentColor;
  final Color softColor;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.unit = '',
    this.accentColor = BeeColors.brown,
    this.softColor = BeeColors.field,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BeeDecorations.card(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(150),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: BeeColors.brownDark,
                      ),
                    ),
                    if (unit.isNotEmpty && value != '-')
                      TextSpan(
                        text: ' $unit',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: BeeColors.brownMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: BeeColors.brownMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
