import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

class AudioAiInsight {
  final String title;
  final String subtitle;
  final String advice;
  final Color color;
  final Color softBg;
  final IconData icon;

  const AudioAiInsight({
    required this.title,
    required this.subtitle,
    required this.advice,
    required this.color,
    required this.softBg,
    required this.icon,
  });
}

AudioAiInsight getAudioInsight(String? label, String? status) {
  if (status == 'pending') {
    return const AudioAiInsight(
      title: 'Menunggu analisis AI',
      subtitle: 'Rekaman tersimpan, menunggu proses klasifikasi suara',
      advice: 'Pastikan layanan AI (ML_URL) aktif lalu tekan Analisis Ulang.',
      color: BeeColors.humidAccent,
      softBg: BeeColors.humidSoft,
      icon: Icons.hourglass_top_rounded,
    );
  }
  if (status == 'failed') {
    return const AudioAiInsight(
      title: 'Analisis AI gagal',
      subtitle: 'Terjadi kendala saat memproses file suara',
      advice: 'Periksa koneksi ke layanan ML dan coba analisis ulang.',
      color: BeeColors.errorFg,
      softBg: BeeColors.errorBg,
      icon: Icons.error_outline_rounded,
    );
  }

  switch (label) {
    case 'healthy':
      return const AudioAiInsight(
        title: 'Koloni sehat',
        subtitle: 'Pola frekuensi dengungan stabil & normal',
        advice: 'Pertahankan ventilasi dan jadwal pemeriksaan rutin.',
        color: BeeColors.statusActive,
        softBg: BeeColors.okSoft,
        icon: Icons.spatial_audio_rounded,
      );
    case 'stressed':
      return const AudioAiInsight(
        title: 'Koloni stres',
        subtitle: 'Terdeteksi dengungan gelisah di atas pola normal',
        advice:
            'Cek suhu sarang, gangguan hama (semut/kumbang), atau kekurangan pakan.',
        color: BeeColors.statusWeak,
        softBg: BeeColors.warnSoft,
        icon: Icons.graphic_eq_rounded,
      );
    case 'swarming':
      return const AudioAiInsight(
        title: 'Indikasi swarming',
        subtitle: 'Frekuensi suara meningkat tajam sebelum koloni memecah',
        advice:
            'Segera periksa sel ratu baru dan pertimbangkan tambah frame/kotak.',
        color: BeeColors.tempAccent,
        softBg: BeeColors.tempSoft,
        icon: Icons.warning_amber_rounded,
      );
    case 'queenless':
      return const AudioAiInsight(
        title: 'Kemungkinan ratu hilang',
        subtitle: 'Pola dengungan rendah dan bergetar khas tanpa ratu',
        advice:
            'Periksa keberadaan ratu atau larva muda; siapkan pengenalan ratu baru.',
        color: BeeColors.errorFg,
        softBg: BeeColors.errorBg,
        icon: Icons.psychology_alt_rounded,
      );
    default:
      return const AudioAiInsight(
        title: 'Belum ada hasil suara',
        subtitle: 'Menunggu rekaman audio pertama dari sensor mikrofon IoT',
        advice:
            'Pastikan modul mikrofon ESP32 terpasang dan mengirim ke /iot/audio.',
        color: BeeColors.brownMuted,
        softBg: BeeColors.surface,
        icon: Icons.mic_none_rounded,
      );
  }
}

/// Ekstrak puncak gelombang amplitudo dari file PCM WAV (16-bit) secara murni di Dart.
List<double> extractWavWaveform(Uint8List bytes, {int bars = 32}) {
  if (bytes.length < 44) return const [];
  // Cek header RIFF..WAVE
  if (bytes[0] != 0x52 ||
      bytes[1] != 0x49 ||
      bytes[2] != 0x46 ||
      bytes[3] != 0x46) {
    return const [];
  }

  final bd = ByteData.sublistView(bytes);
  // Cari chunk 'data'
  var offset = 12;
  var dataStart = -1;
  var dataLen = 0;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = bd.getUint32(offset + 4, Endian.little);
    if (id == 'data') {
      dataStart = offset + 8;
      dataLen = math.min(size, bytes.length - dataStart);
      break;
    }
    offset += 8 + size + (size.isOdd ? 1 : 0);
  }
  if (dataStart < 0 || dataLen < 4) return const [];

  final sampleCount = dataLen ~/ 2;
  final step = math.max(1, sampleCount ~/ bars);
  final peaks = <double>[];
  var maxPeak = 1.0;

  for (var b = 0; b < bars; b++) {
    final s0 = b * step;
    if (s0 >= sampleCount) break;
    final s1 = math.min(sampleCount, s0 + step);
    var peak = 0;
    final stride = math.max(1, (s1 - s0) ~/ 64);
    for (var s = s0; s < s1; s += stride) {
      final idx = dataStart + s * 2;
      if (idx + 1 >= bytes.length) break;
      final v = bd.getInt16(idx, Endian.little).abs();
      if (v > peak) peak = v;
    }
    if (peak > maxPeak) maxPeak = peak.toDouble();
    peaks.add(peak.toDouble());
  }

  if (peaks.isEmpty) return const [];
  return peaks.map((p) => (p / maxPeak).clamp(0.08, 1.0)).toList();
}
