import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import '../hive_status.dart';

/// Satu kartu sarang di dalam kartu apiary: profil koloni, alat IoT terhubung, dan aksi cepat.
class HiveTile extends StatelessWidget {
  final Map hive;
  final List<dynamic> devices;
  final VoidCallback onEdit;
  final VoidCallback onAddDevice;
  final VoidCallback onDelete;
  final VoidCallback? onSimulate;
  final void Function(Map device)? onDeleteDevice;

  const HiveTile({
    super.key,
    required this.hive,
    this.devices = const [],
    required this.onEdit,
    required this.onAddDevice,
    required this.onDelete,
    this.onSimulate,
    this.onDeleteDevice,
  });

  @override
  Widget build(BuildContext context) {
    final status = hive['status'] as String?;
    final color = hiveStatusColor(status);
    final species = hive['species'] as String?;
    final hiveType = hive['hiveType'] as String?;
    final frameCount = hive['frameCount'] as num?;
    final queenStatus = hive['queenStatus'] as String?;
    final notes = (hive['notes'] ?? '').toString().trim();

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.fromLTRB(13, 12, 12, 12),
      decoration: BoxDecoration(
        color: BeeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BeeColors.cardBorder, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withAlpha(32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.hexagon_rounded, color: color, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            hive['name'] ?? '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: BeeColors.brownDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: hiveStatusLabels[status] ?? status ?? 'Aktif',
                          color: color,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (species != null)
                          _MetaTag(
                            icon: Icons.bug_report_outlined,
                            text: hiveSpeciesLabels[species] ?? species,
                          ),
                        if (hiveType != null)
                          _MetaTag(
                            icon: Icons.inventory_2_outlined,
                            text: frameCount != null && frameCount > 0
                                ? '${hiveTypeLabels[hiveType] ?? hiveType} • ${frameCount.toInt()} frame'
                                : (hiveTypeLabels[hiveType] ?? hiveType),
                          ),
                        if (queenStatus != null)
                          _MetaTag(
                            icon: Icons.workspace_premium_outlined,
                            text:
                                queenStatusLabels[queenStatus] ?? queenStatus,
                            color: queenStatusColor(queenStatus),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                color: BeeColors.brownMuted,
              ),
            ),
          ],
          if (devices.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: BeeColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < devices.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 10, color: BeeColors.cardBorder),
                    _DeviceRow(
                      device: devices[i] as Map,
                      onDelete: onDeleteDevice == null
                          ? null
                          : () => onDeleteDevice!(devices[i] as Map),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionChip(
                icon: Icons.edit_outlined,
                label: 'Edit',
                onTap: onEdit,
              ),
              const SizedBox(width: 6),
              _ActionChip(
                icon: Icons.sensors_rounded,
                label: '+ IoT',
                onTap: onAddDevice,
              ),
              if (onSimulate != null) ...[
                const SizedBox(width: 6),
                _ActionChip(
                  icon: Icons.science_outlined,
                  label: 'Simulasi',
                  onTap: onSimulate!,
                ),
              ],
              const Spacer(),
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
                    child: const Icon(Icons.delete_outline_rounded,
                        size: 18, color: BeeColors.errorFg),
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

class _DeviceRow extends StatelessWidget {
  final Map device;
  final VoidCallback? onDelete;

  const _DeviceRow({required this.device, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final lastSeen = device['lastSeenAt'] as String?;
    final online = isDeviceOnline(lastSeen);
    final statusColor =
        online ? BeeColors.statusActive : BeeColors.statusInactive;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${device['name'] ?? 'ESP32'} • ${online ? 'Online' : formatRelativeTime(lastSeen)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: BeeColors.brownDark,
            ),
          ),
        ),
        if (onDelete != null)
          InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close_rounded,
                  size: 16, color: BeeColors.brownMuted),
            ),
          ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BeePressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: BeeColors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: BeeColors.brownDark),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: BeeColors.brownDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const _MetaTag({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? BeeColors.brownMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BeeColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.5,
            height: 6.5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
