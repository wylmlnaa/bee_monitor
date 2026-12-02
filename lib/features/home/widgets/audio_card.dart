import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import '../../manage/hive_status.dart';
import 'audio_ai_info.dart';

/// Kartu hasil deteksi suara AI koloni dari alat IoT, lengkap dengan rekomendasi dan akses riwayat.
class AudioCard extends StatelessWidget {
  final Map<String, dynamic>? audio;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onReanalyze;

  const AudioCard({
    super.key,
    required this.audio,
    this.onOpenHistory,
    this.onReanalyze,
  });

  @override
  Widget build(BuildContext context) {
    final label = audio?['label'] as String?;
    final status = audio?['status'] as String?;
    final conf = audio?['confidence'] as num?;
    final recordedAt = audio?['recordedAt'] as String?;
    final durationSec = audio?['durationSec'] as num?;

    final insight = getAudioInsight(label, status);
    final pct =
        conf != null ? (conf * 100).clamp(0, 100).toStringAsFixed(0) : null;
    final canReanalyze =
        audio != null && (status == 'pending' || status == 'failed');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BeeDecorations.card(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: insight.softBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(insight.icon, color: insight.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: BeeColors.brownDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recordedAt != null
                          ? '${formatRelativeTime(recordedAt)}${durationSec != null ? ' • ${durationSec.toInt()} dtk' : ''}'
                          : insight.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: BeeColors.brownMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (pct != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: insight.softBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: insight.color,
                    ),
                  ),
                ),
            ],
          ),
          if (conf != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: conf.toDouble().clamp(0.0, 1.0),
                minHeight: 8,
                color: insight.color,
                backgroundColor: BeeColors.surface,
              ),
            ),
          ],
          if (audio != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: BeeColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BeeColors.cardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates_outlined,
                      size: 16, color: insight.color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight.advice,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: BeeColors.brownDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (onOpenHistory != null || (canReanalyze && onReanalyze != null)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (canReanalyze && onReanalyze != null) ...[
                  BeePillButton(
                    label: 'Analisis ulang',
                    icon: Icons.auto_awesome_rounded,
                    onPressed: onReanalyze!,
                    backgroundColor: BeeColors.forestDark,
                    foregroundColor: Colors.white,
                  ),
                  const SizedBox(width: 8),
                ],
                if (onOpenHistory != null)
                  Expanded(
                    child: BeePressable(
                      onTap: onOpenHistory,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: BeeColors.forestSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: BeeColors.cardBorder),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_rounded,
                                size: 17, color: BeeColors.forestDark),
                            SizedBox(width: 6),
                            Text(
                              'Riwayat & Gelombang Suara AI',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: BeeColors.forestDark,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.chevron_right_rounded,
                                size: 18, color: BeeColors.forestDark),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
