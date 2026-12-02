import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/api.dart';
import '../../core/theme/bee_colors.dart';
import '../../core/widgets/bee_form_kit.dart';
import '../../core/widgets/bee_snackbar.dart';
import '../admin/admin_dashboard_page.dart';
import '../auth/login_page.dart';
import '../manage/hive_status.dart';
import '../manage/manage_page.dart';
import 'audio_history_page.dart';
import 'widgets/alerts_card.dart';
import 'widgets/audio_card.dart';
import 'widgets/empty_hives.dart';
import 'widgets/home_header.dart';
import 'widgets/line_chart_card.dart';
import 'widgets/metric_card.dart';

/// Beranda: pantauan kondisi sarang full-width & responsif.
class HomePage extends StatefulWidget {
  final String userName;
  final String userRole;
  final String? userId;

  const HomePage({
    super.key,
    required this.userName,
    this.userRole = 'user',
    this.userId,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> hives = [];
  String? hiveId;
  Map<String, dynamic>? latest;
  List<dynamic> readings = [];
  bool loading = true;
  String? error;

  String _chartMetric = 'temperature';
  int _rangeDays = 1;
  Timer? _pollTimer;
  bool _polling = false;

  @override
  void initState() {
    super.initState();
    loadHives();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted || loading || _polling || hiveId == null) return;
      _polling = true;
      await loadData();
      _polling = false;
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> loadHives() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      hives = await Api.get('/hives');
      if (hives.isEmpty) {
        hiveId = null;
        latest = null;
        readings = [];
      } else {
        if (!hives.any((h) => h['id'] == hiveId)) hiveId = hives.first['id'];
        await loadData();
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> loadData() async {
    if (hiveId == null) return;
    try {
      final from = DateTime.now()
          .subtract(Duration(days: _rangeDays))
          .toUtc()
          .toIso8601String();
      final res = await Future.wait([
        Api.get('/monitoring/$hiveId/latest'),
        Api.get('/monitoring/$hiveId/readings?from=$from&limit=300'),
      ]);
      latest = Map<String, dynamic>.from(res[0] as Map);
      readings = (res[1] as List).reversed.toList();
      error = null;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() {});
  }

  Future<void> openManage() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ManagePage()));
    if (mounted) loadHives();
  }

  Future<void> openAudioHistory() async {
    if (hiveId == null) return;
    final name = (_activeHive?['name'] ?? 'Sarang').toString();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AudioHistoryPage(hiveId: hiveId!, hiveName: name),
      ),
    );
    if (mounted) loadData();
  }

  Future<void> reanalyzeLatestAudio() async {
    final audioId = (latest?['audio'] as Map?)?['id'] as String?;
    if (hiveId == null || audioId == null) return;
    try {
      await Api.post('/monitoring/$hiveId/audio/$audioId/analyze', {});
      if (!mounted) return;
      showBeeSnack(context, 'Analisis AI suara selesai diperbarui');
      await loadData();
    } catch (e) {
      if (mounted) {
        showBeeSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          icon: Icons.error_outline_rounded,
        );
      }
    }
  }

  Future<void> simulateData() async {
    if (hiveId == null) return;
    try {
      await Api.post('/hives/$hiveId/simulate', {});
      if (!mounted) return;
      showBeeSnack(context, 'Data simulasi berhasil dibuat');
      await loadData();
    } catch (e) {
      if (mounted) {
        showBeeSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          icon: Icons.error_outline_rounded,
        );
      }
    }
  }

  void logout() {
    Api.token = null;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  void openAdminDashboard() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AdminDashboardPage(
          userName: widget.userName,
          currentUserId: widget.userId,
        ),
      ),
    );
  }

  String fmtNum(dynamic v) => v == null ? '-' : (v as num).toStringAsFixed(1);

  Map<String, dynamic>? get _activeHive {
    final fromLatest = latest?['hive'];
    if (fromLatest is Map<String, dynamic>) return fromLatest;
    for (final h in hives) {
      if (h['id'] == hiveId) return h as Map<String, dynamic>;
    }
    return null;
  }

  List<dynamic> _metricRecords(String key) =>
      readings.where((e) => e[key] != null).toList();

  @override
  Widget build(BuildContext context) {
    final reading = latest?['reading'] as Map<String, dynamic>?;
    final audio = latest?['audio'] as Map<String, dynamic>?;
    final alerts = (latest?['alerts'] as List?) ?? [];
    final devices = (latest?['devices'] as List?) ?? [];
    final activeHive = _activeHive;
    final activeStatus = activeHive?['status'] as String?;

    final chartRecords = _metricRecords(_chartMetric);
    final chartValues = chartRecords
        .map<double>((e) => (e[_chartMetric] as num).toDouble())
        .toList();
    final chartTimes = chartRecords
        .map<DateTime?>(
            (e) => DateTime.tryParse((e['recordedAt'] ?? '').toString())?.toLocal())
        .toList();
    final (chartTitle, chartUnit, chartIcon, chartColor, chartSoft) =
        switch (_chartMetric) {
      'outsideTemperature' => (
          'Grafik Suhu Luar',
          ' °C',
          Icons.wb_sunny_outlined,
          BeeColors.honey,
          BeeColors.warnSoft,
        ),
      'humidity' => (
          'Grafik Kelembapan',
          ' %',
          Icons.water_drop_rounded,
          BeeColors.humidAccent,
          BeeColors.humidSoft,
        ),
      'weight' => (
          'Grafik Berat Sarang',
          ' kg',
          Icons.scale_rounded,
          BeeColors.weightAccent,
          BeeColors.weightSoft,
        ),
      _ => (
          'Grafik Suhu Dalam',
          ' °C',
          Icons.thermostat_rounded,
          BeeColors.tempAccent,
          BeeColors.tempSoft,
        ),
    };

    return Scaffold(
      backgroundColor: BeeColors.forestDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeHeader(
              userName: widget.userName,
              hiveCount: hives.length,
              onManage: openManage,
              onLogout: logout,
              onOpenAdmin:
                  widget.userRole == 'admin' ? openAdminDashboard : null,
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: BeeColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                clipBehavior: Clip.antiAlias,
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: BeeColors.forestDark))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;
                          final hPad = isWide ? 24.0 : 16.0;

                          final alertsWidget = AlertsCard(alerts: alerts);
                          final audioWidget = AudioCard(
                            audio: audio,
                            onOpenHistory: openAudioHistory,
                            onReanalyze: reanalyzeLatestAudio,
                          );
                          final chartWidget = LineChartCard(
                            title: chartTitle,
                            values: chartValues,
                            times: chartTimes,
                            showDateInTime: _rangeDays > 1,
                            unit: chartUnit,
                            icon: chartIcon,
                            accentColor: chartColor,
                            softColor: chartSoft,
                            headerBottom: _ChartControls(
                              metric: _chartMetric,
                              rangeDays: _rangeDays,
                              onMetricChanged: (m) =>
                                  setState(() => _chartMetric = m),
                              onRangeChanged: (d) {
                                if (_rangeDays == d) return;
                                setState(() => _rangeDays = d);
                                loadData();
                              },
                            ),
                          );

                          return RefreshIndicator(
                            color: BeeColors.forestDark,
                            backgroundColor: Colors.white,
                            onRefresh: loadHives,
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                  hPad,
                                  20,
                                  hPad,
                                  28 + MediaQuery.of(context).padding.bottom),
                              children: [
                                if (error != null) ...[
                                  BeeErrorBox(error!),
                                  const SizedBox(height: 14),
                                ],
                                if (hives.isEmpty && error == null)
                                  EmptyHives(onAdd: openManage),
                                if (hives.isNotEmpty) ...[
                                  _HiveSelectorBar(
                                    hives: hives,
                                    selectedId: hiveId,
                                    activeStatus: activeStatus,
                                    onSelect: (id) {
                                      if (hiveId == id) return;
                                      setState(() => hiveId = id);
                                      loadData();
                                    },
                                    onRefresh: loadHives,
                                  ),
                                  if (activeHive != null) ...[
                                    const SizedBox(height: 12),
                                    _HiveContextStrip(
                                      hive: activeHive,
                                      devices: devices,
                                      onManage: openManage,
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  if (reading == null) ...[
                                    _NoDataBanner(onSimulate: simulateData),
                                    const SizedBox(height: 14),
                                  ],
                                  if (isWide)
                                    Row(
                                      children: [
                                        MetricCard(
                                          label: 'Suhu Dalam',
                                          value:
                                              fmtNum(reading?['temperature']),
                                          unit: '°C',
                                          icon: Icons.thermostat_rounded,
                                          accentColor: BeeColors.tempAccent,
                                          softColor: BeeColors.tempSoft,
                                        ),
                                        const SizedBox(width: 12),
                                        MetricCard(
                                          label: 'Suhu Luar',
                                          value: fmtNum(
                                              reading?['outsideTemperature']),
                                          unit: '°C',
                                          icon: Icons.wb_sunny_outlined,
                                          accentColor: BeeColors.honey,
                                          softColor: BeeColors.warnSoft,
                                        ),
                                        const SizedBox(width: 12),
                                        MetricCard(
                                          label: 'Kelembapan',
                                          value: fmtNum(reading?['humidity']),
                                          unit: '%',
                                          icon: Icons.water_drop_rounded,
                                          accentColor: BeeColors.humidAccent,
                                          softColor: BeeColors.humidSoft,
                                        ),
                                        const SizedBox(width: 12),
                                        MetricCard(
                                          label: 'Berat',
                                          value: fmtNum(reading?['weight']),
                                          unit: 'kg',
                                          icon: Icons.scale_rounded,
                                          accentColor: BeeColors.weightAccent,
                                          softColor: BeeColors.weightSoft,
                                        ),
                                      ],
                                    )
                                  else
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            MetricCard(
                                              label: 'Suhu Dalam',
                                              value: fmtNum(
                                                  reading?['temperature']),
                                              unit: '°C',
                                              icon: Icons.thermostat_rounded,
                                              accentColor: BeeColors.tempAccent,
                                              softColor: BeeColors.tempSoft,
                                            ),
                                            const SizedBox(width: 10),
                                            MetricCard(
                                              label: 'Suhu Luar',
                                              value: fmtNum(reading?[
                                                  'outsideTemperature']),
                                              unit: '°C',
                                              icon: Icons.wb_sunny_outlined,
                                              accentColor: BeeColors.honey,
                                              softColor: BeeColors.warnSoft,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            MetricCard(
                                              label: 'Kelembapan',
                                              value:
                                                  fmtNum(reading?['humidity']),
                                              unit: '%',
                                              icon: Icons.water_drop_rounded,
                                              accentColor:
                                                  BeeColors.humidAccent,
                                              softColor: BeeColors.humidSoft,
                                            ),
                                            const SizedBox(width: 10),
                                            MetricCard(
                                              label: 'Berat',
                                              value: fmtNum(reading?['weight']),
                                              unit: 'kg',
                                              icon: Icons.scale_rounded,
                                              accentColor:
                                                  BeeColors.weightAccent,
                                              softColor: BeeColors.weightSoft,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  const SizedBox(height: 14),
                                  if (isWide)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 5,
                                          child: Column(
                                            children: [
                                              alertsWidget,
                                              const SizedBox(height: 14),
                                              audioWidget,
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          flex: 6,
                                          child: chartWidget,
                                        ),
                                      ],
                                    )
                                  else ...[
                                    alertsWidget,
                                    const SizedBox(height: 14),
                                    audioWidget,
                                    const SizedBox(height: 14),
                                    chartWidget,
                                  ],
                                ],
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HiveContextStrip extends StatelessWidget {
  final Map<String, dynamic> hive;
  final List<dynamic> devices;
  final VoidCallback onManage;

  const _HiveContextStrip({
    required this.hive,
    required this.devices,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    final species = hive['species'] as String?;
    final hiveType = hive['hiveType'] as String?;
    final frameCount = hive['frameCount'] as num?;
    final queen = hive['queenStatus'] as String?;

    final latestDevice = devices.isNotEmpty ? devices.first as Map : null;
    final lastSeen = latestDevice?['lastSeenAt'] as String?;
    final online = isDeviceOnline(lastSeen);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BeeDecorations.card(radius: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (species != null)
                _InfoBadge(
                  icon: Icons.bug_report_outlined,
                  label: hiveSpeciesLabels[species] ?? species,
                ),
              if (hiveType != null)
                _InfoBadge(
                  icon: Icons.inventory_2_outlined,
                  label: frameCount != null && frameCount > 0
                      ? '${hiveTypeLabels[hiveType] ?? hiveType} (${frameCount.toInt()} frame)'
                      : (hiveTypeLabels[hiveType] ?? hiveType),
                ),
              if (queen != null)
                _InfoBadge(
                  icon: Icons.workspace_premium_outlined,
                  label: queenStatusLabels[queen] ?? queen,
                  color: queenStatusColor(queen),
                ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: latestDevice == null
                      ? BeeColors.statusInactive
                      : (online
                          ? BeeColors.statusActive
                          : BeeColors.statusWeak),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                latestDevice == null
                    ? 'Belum ada alat IoT'
                    : '${latestDevice['name'] ?? 'ESP32'} • ${online ? 'Online' : formatRelativeTime(lastSeen)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BeeColors.brownDark,
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onManage,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Atur',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: BeeColors.forest,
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

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _InfoBadge({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? BeeColors.brownMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: BeeColors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: BeeColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartControls extends StatelessWidget {
  final String metric;
  final int rangeDays;
  final void Function(String) onMetricChanged;
  final void Function(int) onRangeChanged;

  const _ChartControls({
    required this.metric,
    required this.rangeDays,
    required this.onMetricChanged,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    const metrics = [
      ('temperature', 'Suhu Dalam'),
      ('outsideTemperature', 'Suhu Luar'),
      ('humidity', 'Lembap'),
      ('weight', 'Berat'),
    ];
    const ranges = [
      (1, '24J'),
      (7, '7H'),
      (30, '30H'),
    ];

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < metrics.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  _MiniTab(
                    label: metrics[i].$2,
                    selected: metric == metrics[i].$1,
                    onTap: () => onMetricChanged(metrics[i].$1),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          children: [
            for (var i = 0; i < ranges.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              _MiniTab(
                label: ranges[i].$2,
                selected: rangeDays == ranges[i].$1,
                onTap: () => onRangeChanged(ranges[i].$1),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MiniTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MiniTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BeePressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? BeeColors.forestDark : BeeColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? BeeColors.forestDark : BeeColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : BeeColors.brownMuted,
          ),
        ),
      ),
    );
  }
}

class _HiveSelectorBar extends StatelessWidget {
  final List<dynamic> hives;
  final String? selectedId;
  final String? activeStatus;
  final void Function(String id) onSelect;
  final VoidCallback onRefresh;

  const _HiveSelectorBar({
    required this.hives,
    required this.selectedId,
    required this.activeStatus,
    required this.onSelect,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = hiveStatusColor(activeStatus);
    final statusLabel =
        hiveStatusLabels[activeStatus] ?? activeStatus ?? 'Aktif';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Pilih Sarang',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: BeeColors.brownDark,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(28),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: BoxDecoration(
                        color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Tooltip(
              message: 'Muat ulang data',
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BeeColors.cardBorder),
                ),
                child: BeePressable(
                  onTap: onRefresh,
                  borderRadius: BorderRadius.circular(10),
                  child: const Center(
                    child: Icon(Icons.refresh_rounded,
                        size: 18, color: BeeColors.brownDark),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < hives.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _HiveChip(
                  name: (hives[i]['name'] ?? '-').toString(),
                  status: hives[i]['status'] as String?,
                  selected: hives[i]['id'] == selectedId,
                  onTap: () => onSelect(hives[i]['id'] as String),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HiveChip extends StatelessWidget {
  final String name;
  final String? status;
  final bool selected;
  final VoidCallback onTap;

  const _HiveChip({
    required this.name,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor = hiveStatusColor(status);
    const radius = BorderRadius.all(Radius.circular(12));

    return Container(
      decoration: BoxDecoration(
        color: selected ? BeeColors.forestDark : Colors.white,
        borderRadius: radius,
        border: Border.all(
          color: selected ? BeeColors.forestDark : BeeColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: BeePressable(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                name,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : BeeColors.brownDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _NoDataBanner extends StatelessWidget {
  final VoidCallback onSimulate;
  const _NoDataBanner({required this.onSimulate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BeeColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.sensors_off_rounded,
              size: 36, color: BeeColors.brownMuted),
          const SizedBox(height: 10),
          const Text(
            'Belum ada data sensor untuk sarang ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: BeeColors.brownMuted,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Isi data simulasi agar dashboard terisi data contoh\n(suhu, berat, kelembapan, dan deteksi suara AI).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: BeeColors.brownMuted),
          ),
          const SizedBox(height: 14),
          BeePressable(
            onTap: onSimulate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: BeeColors.forestDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.science_outlined, size: 17, color: Colors.white),
                  SizedBox(width: 7),
                  Text(
                    'Isi Data Simulasi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
