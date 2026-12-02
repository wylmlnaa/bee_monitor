import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import 'hive_tile.dart';

/// Kartu satu apiary berisi daftar sarang, perangkat IoT, dan aksinya.
class ApiaryCard extends StatelessWidget {
  final Map apiary;
  final List hives; // sarang milik apiary ini
  final List<dynamic> devices;
  final VoidCallback onAddHive;
  final VoidCallback? onEditApiary;
  final VoidCallback onDeleteApiary;
  final void Function(Map hive)? onEditHive;
  final void Function(Map hive) onAddDevice;
  final void Function(Map hive) onDeleteHive;
  final void Function(Map hive)? onSimulateHive;
  final void Function(Map device)? onDeleteDevice;

  const ApiaryCard({
    super.key,
    required this.apiary,
    required this.hives,
    this.devices = const [],
    required this.onAddHive,
    this.onEditApiary,
    required this.onDeleteApiary,
    this.onEditHive,
    required this.onAddDevice,
    required this.onDeleteHive,
    this.onSimulateHive,
    this.onDeleteDevice,
  });

  @override
  Widget build(BuildContext context) {
    final location = (apiary['location'] ?? '').toString().trim();
    final locationText =
        location.isEmpty ? 'Lokasi belum diisi' : location;
    final description = (apiary['description'] ?? '').toString().trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BeeDecorations.card(radius: 20),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: BeeColors.forestDark,
          collapsedIconColor: BeeColors.forestDark,
          tilePadding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: BeeColors.forestSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.hive_outlined,
                color: BeeColors.forestDark, size: 22),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  apiary['name'] ?? '-',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: BeeColors.brownDark,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: BeeColors.forestSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${hives.length} sarang',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BeeColors.forestDark,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.place_outlined,
                        size: 14, color: BeeColors.brownMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        locationText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: BeeColors.brownMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: BeeColors.brownMuted.withAlpha(200),
                    ),
                  ),
                ],
              ],
            ),
          ),
          children: [
            const Divider(height: 1, color: BeeColors.cardBorder),
            const SizedBox(height: 12),
            if (hives.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: BeeColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BeeColors.cardBorder),
                  ),
                  child: const Text(
                    'Belum ada sarang di apiary ini.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: BeeColors.brownMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            for (final h in hives)
              HiveTile(
                hive: h as Map,
                devices: devices.where((d) => d['hive'] == h['id']).toList(),
                onEdit: () => onEditHive?.call(h),
                onAddDevice: () => onAddDevice(h),
                onDelete: () => onDeleteHive(h),
                onSimulate: onSimulateHive == null
                    ? null
                    : () => onSimulateHive!(h),
                onDeleteDevice: onDeleteDevice,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Row(
                children: [
                  BeePillButton(
                    label: 'Tambah sarang',
                    icon: Icons.add_rounded,
                    onPressed: onAddHive,
                    backgroundColor: BeeColors.forestSoft,
                    foregroundColor: BeeColors.forestDark,
                    borderColor: BeeColors.cardBorder,
                  ),
                  const Spacer(),
                  if (onEditApiary != null) ...[
                    BeePressable(
                      onTap: onEditApiary,
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 9),
                        decoration: BoxDecoration(
                          color: BeeColors.surface,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: BeeColors.cardBorder),
                        ),
                        child: const Icon(Icons.edit_outlined,
                            size: 18, color: BeeColors.brownDark),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  BeePressable(
                    onTap: onDeleteApiary,
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: BeeColors.errorBg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 18, color: BeeColors.errorFg),
                          SizedBox(width: 5),
                          Text(
                            'Hapus',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: BeeColors.errorFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
