import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import '../../manage/hive_status.dart';

/// Tab daftar seluruh sarang lintas peternak untuk Admin.
class AdminHivesTab extends StatefulWidget {
  final List<dynamic> hives;
  final void Function(Map hive) onSimulate;
  final void Function(Map hive) onDelete;

  const AdminHivesTab({
    super.key,
    required this.hives,
    required this.onSimulate,
    required this.onDelete,
  });

  @override
  State<AdminHivesTab> createState() => _AdminHivesTabState();
}

class _AdminHivesTabState extends State<AdminHivesTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.hives.where((h) {
      if (q.isEmpty) return true;
      final name = (h['name'] ?? '').toString().toLowerCase();
      final owner = (h['user']?['name'] ?? '').toString().toLowerCase();
      final apiary = (h['apiary']?['name'] ?? '').toString().toLowerCase();
      return name.contains(q) || owner.contains(q) || apiary.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: beeInputDecoration(
            'Cari nama sarang, apiary, atau pemilik...',
            Icons.search_rounded,
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BeeDecorations.card(radius: 18),
            child: const Center(
              child: Text(
                'Belum ada sarang yang cocok.',
                style: TextStyle(color: BeeColors.brownMuted),
              ),
            ),
          )
        else
          for (final h in filtered) ...[
            _AdminHiveRow(
              hive: h as Map,
              onSimulate: () => widget.onSimulate(h),
              onDelete: () => widget.onDelete(h),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _AdminHiveRow extends StatelessWidget {
  final Map hive;
  final VoidCallback onSimulate;
  final VoidCallback onDelete;

  const _AdminHiveRow({
    required this.hive,
    required this.onSimulate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final status = hive['status'] as String?;
    final color = hiveStatusColor(status);
    final species = hive['species'] as String?;
    final owner = hive['user'] as Map?;
    final apiary = hive['apiary'] as Map?;
    final deviceCount = (hive['deviceCount'] as num?)?.toInt() ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BeeDecorations.card(radius: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.hexagon_rounded, color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (hive['name'] ?? '-').toString(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BeeColors.brownDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withAlpha(28),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          hiveStatusLabels[status] ?? status ?? 'Aktif',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Pemilik: ${owner?['name'] ?? '-'} • Apiary: ${apiary?['name'] ?? '-'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: BeeColors.brownMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${hiveSpeciesLabels[species] ?? species ?? '-'} • $deviceCount alat IoT',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: BeeColors.brownMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BeePressable(
                onTap: onSimulate,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: BeeColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BeeColors.cardBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.science_outlined,
                          size: 15, color: BeeColors.brownDark),
                      SizedBox(width: 5),
                      Text(
                        'Simulasi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BeeColors.brownDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Hapus sarang',
                child: BeePressable(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: BeeColors.errorBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: BeeColors.errorFg,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
