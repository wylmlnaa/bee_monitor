import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../home/widgets/audio_ai_info.dart';
import '../../manage/hive_status.dart';

/// Tab ringkasan global untuk Admin: KPI, distribusi status, dan deteksi AI terbaru.
class AdminOverviewTab extends StatelessWidget {
  final Map<String, dynamic> overview;
  final bool isWide;

  const AdminOverviewTab({
    super.key,
    required this.overview,
    required this.isWide,
  });

  int _num(Map? map, String key) => (map?[key] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final counts = overview['counts'] as Map?;
    final hiveStatus = overview['hiveStatus'] as Map?;
    final audioLabels = overview['audioLabels'] as Map?;
    final recentAudios = (overview['recentAudios'] as List?) ?? const [];

    final totalUsers = _num(counts, 'users');
    final admins = _num(counts, 'admins');
    final apiaries = _num(counts, 'apiaries');
    final hives = _num(counts, 'hives');
    final devices = _num(counts, 'devices');
    final onlineDevices = _num(counts, 'onlineDevices');
    final readings = _num(counts, 'readings');
    final audios = _num(counts, 'audios');

    final cards = [
      _KpiCard(
        label: 'Total Pengguna',
        value: '$totalUsers',
        sub: '$admins admin • ${totalUsers - admins} peternak',
        icon: Icons.group_outlined,
        accent: BeeColors.forestDark,
        soft: BeeColors.forestSoft,
      ),
      _KpiCard(
        label: 'Apiary & Sarang',
        value: '$hives',
        sub: '$apiaries apiary terdaftar',
        icon: Icons.hive_outlined,
        accent: BeeColors.weightAccent,
        soft: BeeColors.weightSoft,
      ),
      _KpiCard(
        label: 'Perangkat IoT',
        value: '$onlineDevices / $devices',
        sub: 'Online dalam 15 menit terakhir',
        icon: Icons.sensors_rounded,
        accent: BeeColors.humidAccent,
        soft: BeeColors.humidSoft,
      ),
      _KpiCard(
        label: 'Data Sensor & AI',
        value: '$audios',
        sub: '$readings pembacaan sensor',
        icon: Icons.graphic_eq_rounded,
        accent: BeeColors.tempAccent,
        soft: BeeColors.tempSoft,
      ),
    ];

    final statusPanel = _DistributionCard(
      title: 'Status Koloni Sarang',
      total: hives,
      items: [
        _DistItem('Aktif', _num(hiveStatus, 'active'), BeeColors.statusActive),
        _DistItem('Lemah', _num(hiveStatus, 'weak'), BeeColors.statusWeak),
        _DistItem(
            'Nonaktif', _num(hiveStatus, 'inactive'), BeeColors.statusInactive),
      ],
    );

    final aiPanel = _DistributionCard(
      title: 'Distribusi Deteksi Suara AI',
      total: audios,
      items: [
        _DistItem('Sehat', _num(audioLabels, 'healthy'), BeeColors.statusActive),
        _DistItem('Stres', _num(audioLabels, 'stressed'), BeeColors.statusWeak),
        _DistItem(
            'Swarming', _num(audioLabels, 'swarming'), BeeColors.tempAccent),
        _DistItem(
            'Tanpa Ratu', _num(audioLabels, 'queenless'), BeeColors.errorFg),
        _DistItem(
            'Pending', _num(audioLabels, 'pending'), BeeColors.statusInactive),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWide)
          Row(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: cards[i]),
              ],
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          ),
        const SizedBox(height: 16),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: statusPanel),
              const SizedBox(width: 14),
              Expanded(child: aiPanel),
            ],
          )
        else ...[
          statusPanel,
          const SizedBox(height: 14),
          aiPanel,
        ],
        const SizedBox(height: 16),
        _RecentAudiosCard(audios: recentAudios),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color accent;
  final Color soft;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.accent,
    required this.soft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BeeDecorations.card(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: BeeColors.brownMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              color: BeeColors.brownDark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: BeeColors.brownMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistItem {
  final String label;
  final int count;
  final Color color;
  const _DistItem(this.label, this.count, this.color);
}

class _DistributionCard extends StatelessWidget {
  final String title;
  final int total;
  final List<_DistItem> items;

  const _DistributionCard({
    required this.title,
    required this.total,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BeeDecorations.card(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BeeColors.brownDark,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _BarRow(item: items[i], total: total),
          ],
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final _DistItem item;
  final int total;
  const _BarRow({required this.item, required this.total});

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (item.count / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration:
                  BoxDecoration(color: item.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                item.label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: BeeColors.brownDark,
                ),
              ),
            ),
            Text(
              '${item.count}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: BeeColors.brownDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: BeeColors.surface,
            valueColor: AlwaysStoppedAnimation<Color>(item.color),
          ),
        ),
      ],
    );
  }
}

class _RecentAudiosCard extends StatelessWidget {
  final List<dynamic> audios;
  const _RecentAudiosCard({required this.audios});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BeeDecorations.card(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.graphic_eq_rounded,
                  size: 19, color: BeeColors.forestDark),
              SizedBox(width: 8),
              Text(
                'Deteksi Suara AI Terbaru (Global)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BeeColors.brownDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (audios.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada rekaman suara dari seluruh sarang.',
                style: TextStyle(color: BeeColors.brownMuted),
              ),
            )
          else
            for (var i = 0; i < audios.length; i++) ...[
              if (i > 0) const Divider(height: 14, color: BeeColors.cardBorder),
              _RecentAudioRow(audio: audios[i] as Map),
            ],
        ],
      ),
    );
  }
}

class _RecentAudioRow extends StatelessWidget {
  final Map audio;
  const _RecentAudioRow({required this.audio});

  @override
  Widget build(BuildContext context) {
    final hive = audio['hive'] as Map?;
    final hiveName = (hive?['name'] ?? 'Sarang').toString();
    final insight = getAudioInsight(
      audio['label'] as String?,
      audio['status'] as String?,
    );
    final conf = audio['confidence'] as num?;
    final confText =
        conf != null ? '${(conf.toDouble() * 100).round()}%' : '-';
    final timeText = formatRelativeTime(audio['recordedAt'] as String?);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: insight.softBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(insight.icon, size: 18, color: insight.color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hiveName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: BeeColors.brownDark,
                ),
              ),
              Text(
                '${insight.title} • Akurasi $confText',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: insight.color,
                ),
              ),
            ],
          ),
        ),
        Text(
          timeText,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: BeeColors.brownMuted,
          ),
        ),
      ],
    );
  }
}
