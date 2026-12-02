import 'package:flutter/material.dart';

import '../../core/theme/bee_colors.dart';

const Map<String, String> hiveStatusLabels = {
  'active': 'Aktif',
  'inactive': 'Nonaktif',
  'weak': 'Lemah',
};

Color hiveStatusColor(String? s) {
  switch (s) {
    case 'weak':
      return BeeColors.statusWeak;
    case 'inactive':
      return BeeColors.statusInactive;
    default:
      return BeeColors.statusActive;
  }
}

const Map<String, String> hiveSpeciesLabels = {
  'apis_mellifera': 'Apis mellifera',
  'apis_cerana': 'Apis cerana (Lokal)',
  'trigona': 'Trigona / Klanceng',
  'apis_dorsata': 'Apis dorsata',
  'other': 'Lainnya',
};

const Map<String, String> hiveTypeLabels = {
  'langstroth': 'Kotak Langstroth',
  'topbar': 'Top-Bar Hive',
  'klanceng_box': 'Kotak Klanceng',
  'traditional': 'Tradisional / Gelodok',
  'other': 'Lainnya',
};

const Map<String, String> queenStatusLabels = {
  'present': 'Ratu aktif',
  'new': 'Ratu baru',
  'weak': 'Ratu lemah',
  'queenless': 'Tanpa ratu',
  'unknown': 'Belum dicek',
};

Color queenStatusColor(String? q) {
  switch (q) {
    case 'new':
      return BeeColors.humidAccent;
    case 'weak':
      return BeeColors.statusWeak;
    case 'queenless':
      return BeeColors.errorFg;
    case 'unknown':
      return BeeColors.statusInactive;
    default:
      return BeeColors.statusActive;
  }
}

/// Ambang batas default sesuai spesies lebah.
({double tempMin, double tempMax, double humidityMax, double weightDropKg})
    speciesDefaultThresholds(String species) {
  switch (species) {
    case 'apis_cerana':
      return (tempMin: 30, tempMax: 36, humidityMax: 80, weightDropKg: 1.5);
    case 'trigona':
      return (tempMin: 26, tempMax: 35, humidityMax: 85, weightDropKg: 0.5);
    case 'apis_dorsata':
      return (tempMin: 28, tempMax: 37, humidityMax: 80, weightDropKg: 2.5);
    case 'apis_mellifera':
      return (tempMin: 32, tempMax: 37, humidityMax: 75, weightDropKg: 2.0);
    default:
      return (tempMin: 30, tempMax: 38, humidityMax: 80, weightDropKg: 2.0);
  }
}

bool isDeviceOnline(String? iso) {
  if (iso == null || iso.isEmpty) return false;
  final dt = DateTime.tryParse(iso);
  if (dt == null) return false;
  return DateTime.now().difference(dt.toLocal()).inMinutes <= 15;
}

String formatRelativeTime(String? iso) {
  if (iso == null || iso.isEmpty) return 'Belum mengirim data';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return 'Belum mengirim data';
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}
