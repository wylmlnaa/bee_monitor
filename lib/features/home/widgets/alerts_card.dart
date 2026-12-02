import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

/// Kartu peringatan kondisi sarang dengan tampilan status modern.
class AlertsCard extends StatelessWidget {
  final List alerts;
  const AlertsCard({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    final ok = alerts.isEmpty;
    final color = ok ? BeeColors.statusActive : BeeColors.statusWeak;
    final bgColor = ok ? Colors.white : BeeColors.warnSoft;
    final borderColor =
        ok ? BeeColors.cardBorder : BeeColors.statusWeak.withAlpha(110);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BeeDecorations.card(
        color: bgColor,
        borderColor: borderColor,
        radius: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ok ? BeeColors.okSoft : color.withAlpha(36),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  ok
                      ? Icons.verified_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ok ? 'Semua normal' : 'Perlu perhatian',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: BeeColors.brownDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ok
                          ? 'Tidak ada peringatan aktif pada sarang ini'
                          : '${alerts.length} peringatan perlu dicek',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: BeeColors.brownMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: ok ? BeeColors.okSoft : color.withAlpha(36),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  ok ? 'Aman' : '${alerts.length} Aktif',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (!ok) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(200),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < alerts.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            alerts[i].toString(),
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                              color: BeeColors.brownDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
