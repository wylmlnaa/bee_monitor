import 'package:flutter/material.dart';

import '../../core/services/api.dart';
import '../../core/theme/bee_colors.dart';
import '../../core/widgets/bee_form_kit.dart';
import '../../core/widgets/bee_snackbar.dart';
import '../manage/hive_status.dart';
import 'widgets/audio_ai_info.dart';

/// Halaman riwayat deteksi AI suara lebah full-width & responsif.
class AudioHistoryPage extends StatefulWidget {
  final String hiveId;
  final String hiveName;

  const AudioHistoryPage({
    super.key,
    required this.hiveId,
    required this.hiveName,
  });

  @override
  State<AudioHistoryPage> createState() => _AudioHistoryPageState();
}

class _AudioHistoryPageState extends State<AudioHistoryPage> {
  List<dynamic> items = [];
  bool loading = true;
  String? error;
  String filter = 'all';

  final Map<String, List<double>> _waveforms = {};
  final Map<String, String> _audioErrors = {};
  final Set<String> _loadingAudio = {};
  final Set<String> _analyzing = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await Api.get('/monitoring/${widget.hiveId}/audio');
      items = res as List;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> inspectWaveform(String audioId) async {
    if (_loadingAudio.contains(audioId)) return;
    setState(() {
      _loadingAudio.add(audioId);
      _audioErrors.remove(audioId);
    });
    try {
      final bytes =
          await Api.getBytes('/monitoring/${widget.hiveId}/audio/$audioId/file');
      final bars = extractWavWaveform(bytes, bars: 36);
      if (bars.isEmpty) {
        _audioErrors[audioId] =
            'File audio diterima (${(bytes.length / 1024).toStringAsFixed(1)} KB), format non-PCM WAV.';
      } else {
        _waveforms[audioId] = bars;
      }
    } catch (e) {
      _audioErrors[audioId] = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _loadingAudio.remove(audioId));
  }

  Future<void> reanalyze(String audioId) async {
    if (_analyzing.contains(audioId)) return;
    setState(() => _analyzing.add(audioId));
    try {
      await Api.post(
          '/monitoring/${widget.hiveId}/audio/$audioId/analyze', {});
      if (!mounted) return;
      showBeeSnack(context, 'Analisis AI selesai diperbarui');
      await load();
    } catch (e) {
      if (mounted) {
        showBeeSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          icon: Icons.error_outline_rounded,
        );
      }
    }
    if (mounted) setState(() => _analyzing.remove(audioId));
  }

  List<dynamic> get _filtered {
    if (filter == 'all') return items;
    if (filter == 'pending') {
      return items
          .where((e) => e['status'] == 'pending' || e['status'] == 'failed')
          .toList();
    }
    return items.where((e) => e['label'] == filter).toList();
  }

  int _count(String key) {
    if (key == 'all') return items.length;
    if (key == 'pending') {
      return items
          .where((e) => e['status'] == 'pending' || e['status'] == 'failed')
          .length;
    }
    return items.where((e) => e['label'] == key).length;
  }

  Widget _buildTile(Map<String, dynamic> raw) {
    return _AudioHistoryTile(
      rec: raw,
      waveform: _waveforms[raw['id']],
      audioError: _audioErrors[raw['id']],
      loadingWave: _loadingAudio.contains(raw['id']),
      analyzing: _analyzing.contains(raw['id']),
      onLoadWave: () => inspectWaveform(raw['id'] as String),
      onAnalyze: () => reanalyze(raw['id'] as String),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    const filters = [
      ('all', 'Semua'),
      ('healthy', 'Sehat'),
      ('stressed', 'Stres'),
      ('swarming', 'Swarming'),
      ('queenless', 'Ratu hilang'),
      ('pending', 'Menunggu'),
    ];

    return Scaffold(
      backgroundColor: BeeColors.forestDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration:
                  const BoxDecoration(gradient: BeeDecorations.headerGradient),
              child: Row(
                children: [
                  const BeeBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Riwayat Suara AI',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          widget.hiveName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withAlpha(205),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
                          final isWide = constraints.maxWidth >= 880;
                          final hPad = isWide ? 24.0 : 16.0;

                          return RefreshIndicator(
                            color: BeeColors.forestDark,
                            onRefresh: load,
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                  hPad,
                                  18,
                                  hPad,
                                  28 + MediaQuery.of(context).padding.bottom),
                              children: [
                                if (error != null) ...[
                                  BeeErrorBox(error!),
                                  const SizedBox(height: 14),
                                ],
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < filters.length; i++) ...[
                                        if (i > 0) const SizedBox(width: 8),
                                        _FilterChip(
                                          label:
                                              '${filters[i].$2} (${_count(filters[i].$1)})',
                                          selected: filter == filters[i].$1,
                                          onTap: () => setState(
                                              () => filter = filters[i].$1),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (list.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(28),
                                    decoration: BeeDecorations.card(radius: 20),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.graphic_eq_rounded,
                                            size: 40,
                                            color: BeeColors.brownMuted),
                                        SizedBox(height: 10),
                                        Text(
                                          'Belum ada rekaman suara untuk filter ini',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: BeeColors.brownDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (isWide)
                                  for (var i = 0; i < list.length; i += 2)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _buildTile(list[i]
                                              as Map<String, dynamic>),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: i + 1 < list.length
                                              ? _buildTile(list[i + 1]
                                                  as Map<String, dynamic>)
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    )
                                else
                                  for (final raw in list)
                                    _buildTile(raw as Map<String, dynamic>),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BeePressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? BeeColors.forestDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? BeeColors.forestDark : BeeColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : BeeColors.brownDark,
          ),
        ),
      ),
    );
  }
}

class _AudioHistoryTile extends StatelessWidget {
  final Map<String, dynamic> rec;
  final List<double>? waveform;
  final String? audioError;
  final bool loadingWave;
  final bool analyzing;
  final VoidCallback onLoadWave;
  final VoidCallback onAnalyze;

  const _AudioHistoryTile({
    required this.rec,
    required this.waveform,
    required this.audioError,
    required this.loadingWave,
    required this.analyzing,
    required this.onLoadWave,
    required this.onAnalyze,
  });

  @override
  Widget build(BuildContext context) {
    final label = rec['label'] as String?;
    final status = rec['status'] as String?;
    final conf = rec['confidence'] as num?;
    final duration = rec['durationSec'] as num?;
    final recordedAt = rec['recordedAt'] as String?;
    final insight = getAudioInsight(label, status);
    final pct =
        conf != null ? (conf * 100).clamp(0, 100).toStringAsFixed(0) : null;
    final canReanalyze = status == 'pending' || status == 'failed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BeeDecorations.card(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: insight.softBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(insight.icon, color: insight.color, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BeeColors.brownDark,
                      ),
                    ),
                    Text(
                      '${formatRelativeTime(recordedAt)}${duration != null ? ' • ${duration.toInt()} dtk' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: BeeColors.brownMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (pct != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: insight.softBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: insight.color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            insight.advice,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.35,
              color: BeeColors.brownDark,
            ),
          ),
          if (waveform != null && waveform!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: BeeColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BeeColors.cardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (final v in waveform!)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.2),
                        child: FractionallySizedBox(
                          heightFactor: v,
                          child: Container(
                            decoration: BoxDecoration(
                              color: insight.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (audioError != null) ...[
            const SizedBox(height: 10),
            Text(
              audioError!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: BeeColors.brownMuted,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              BeePressable(
                onTap: loadingWave ? null : onLoadWave,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: BeeColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BeeColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (loadingWave)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: BeeColors.forestDark),
                        )
                      else
                        const Icon(Icons.graphic_eq_rounded,
                            size: 16, color: BeeColors.forestDark),
                      const SizedBox(width: 6),
                      Text(
                        waveform != null
                            ? 'Muat ulang gelombang'
                            : 'Lihat gelombang audio',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BeeColors.forestDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (canReanalyze) ...[
                const SizedBox(width: 8),
                BeePressable(
                  onTap: analyzing ? null : onAnalyze,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: BeeColors.forestDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (analyzing)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        else
                          const Icon(Icons.auto_awesome_rounded,
                              size: 15, color: BeeColors.beeYellow),
                        const SizedBox(width: 6),
                        const Text(
                          'Analisis AI',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
