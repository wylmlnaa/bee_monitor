import 'package:flutter/material.dart';

import '../../core/services/api.dart';
import '../../core/theme/bee_colors.dart';
import '../../core/widgets/bee_form_kit.dart';
import '../../core/widgets/bee_snackbar.dart';
import 'widgets/apiary_card.dart';
import 'widgets/empty_apiaries.dart';
import 'widgets/manage_dialogs.dart';
import 'widgets/manage_header.dart';

/// Halaman kelola apiary, sarang, dan alat IoT dengan tata letak full-width responsif.
class ManagePage extends StatefulWidget {
  const ManagePage({super.key});

  @override
  State<ManagePage> createState() => _ManagePageState();
}

class _ManagePageState extends State<ManagePage> {
  List<dynamic> apiaries = [];
  List<dynamic> hives = [];
  List<dynamic> devices = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  void _toast(String m) {
    if (!mounted) return;
    showBeeSnack(context, m);
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        Api.get('/apiaries'),
        Api.get('/hives'),
        Api.get('/devices'),
      ]);
      apiaries = results[0] as List;
      hives = results[1] as List;
      devices = results[2] as List;
    } catch (e) {
      error = _msg(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _run(Future<dynamic> Function() action, String okMsg) async {
    try {
      await action();
      _toast(okMsg);
      await load();
    } catch (e) {
      _toast(_msg(e));
    }
  }

  // ---------------- Apiary ----------------
  Future<void> addApiary() async {
    final r = await showApiaryDialog(context);
    if (r == null) return;
    if (r.name.trim().isEmpty) return _toast('Nama apiary wajib diisi');
    await _run(
      () => Api.post('/apiaries', {
        'name': r.name.trim(),
        'location': r.location.trim(),
        'description': r.description.trim(),
      }),
      'Apiary ditambahkan',
    );
  }

  Future<void> editApiary(Map a) async {
    final r = await showApiaryDialog(context, initial: a);
    if (r == null) return;
    if (r.name.trim().isEmpty) return _toast('Nama apiary wajib diisi');
    await _run(
      () => Api.put('/apiaries/${a['id']}', {
        'name': r.name.trim(),
        'location': r.location.trim(),
        'description': r.description.trim(),
      }),
      'Apiary diperbarui',
    );
  }

  Future<void> deleteApiary(Map a) async {
    if (!await showConfirmDialog(context,
        'Hapus apiary "${a['name']}"? Semua sarang di dalamnya ikut terhapus.')) {
      return;
    }
    await _run(() => Api.delete('/apiaries/${a['id']}'), 'Apiary dihapus');
  }

  // ---------------- Hive ----------------
  Map<String, dynamic> _hivePayload(HiveDialogResult r, {String? apiaryId}) {
    return {
      'apiary': ?apiaryId,
      'name': r.name.trim(),
      'status': r.status,
      'species': r.species,
      'hiveType': r.hiveType,
      'frameCount': r.frameCount,
      'queenStatus': r.queenStatus,
      'notes': r.notes.trim(),
      'thresholds': {
        'tempMin': r.tempMin,
        'tempMax': r.tempMax,
        'humidityMax': r.humidityMax,
        'weightDropKg': r.weightDropKg,
      },
    };
  }

  Future<void> addHive(String apiaryId) async {
    final r = await showHiveDialog(context);
    if (r == null) return;
    if (r.name.trim().isEmpty) return _toast('Nama sarang wajib diisi');
    try {
      final created =
          await Api.post('/hives', _hivePayload(r, apiaryId: apiaryId));
      String? deviceKey;
      final createdId = (created is Map) ? created['id']?.toString() : null;
      if (r.pairDevice && createdId != null && createdId.isNotEmpty) {
        final devName = r.deviceName.trim().isNotEmpty
            ? r.deviceName.trim()
            : 'ESP32-${r.name.trim()}';
        final devRes = await Api.post('/devices', {
          'hive': createdId,
          'name': devName,
        });
        deviceKey = devRes['deviceKey'] as String?;
      }
      _toast('Sarang ditambahkan');
      await load();
      if (deviceKey != null && mounted) {
        await showDeviceKeyDialog(context, deviceKey);
      }
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> editHive(Map h) async {
    final r = await showHiveDialog(context, initial: h);
    if (r == null) return;
    if (r.name.trim().isEmpty) return _toast('Nama sarang wajib diisi');
    await _run(
      () => Api.put('/hives/${h['id']}', _hivePayload(r)),
      'Sarang diperbarui',
    );
  }

  Future<void> deleteHive(Map h) async {
    if (!await showConfirmDialog(context, 'Hapus sarang "${h['name']}"?')) {
      return;
    }
    await _run(() => Api.delete('/hives/${h['id']}'), 'Sarang dihapus');
  }

  // ---------------- Alat IoT ----------------
  Future<void> addDevice(Map h) async {
    final name = await showDeviceNameDialog(context, '${h['name']}');
    if (name == null || name.trim().isEmpty) return;

    try {
      final data =
          await Api.post('/devices', {'hive': h['id'], 'name': name.trim()});
      final key = data['deviceKey'] as String;
      await load();
      if (!mounted) return;
      await showDeviceKeyDialog(context, key);
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> deleteDevice(Map d) async {
    if (!await showConfirmDialog(
        context, 'Putuskan dan hapus alat IoT "${d['name']}"?')) {
      return;
    }
    await _run(() => Api.delete('/devices/${d['id']}'), 'Alat IoT dihapus');
  }

  // ------------ Simulasi data dummy ------------
  Future<void> simulateHive(Map h) async {
    if (!await showConfirmDialog(
        context,
        'Isi data simulasi (sensor + AI suara) untuk sarang "${h['name']}"? '
        'Data lama akan diganti.')) {
      return;
    }
    await _run(
      () => Api.post('/hives/${h['id']}/simulate', {}),
      'Data simulasi berhasil dibuat untuk "${h['name']}"',
    );
  }

  Widget _buildApiaryCard(Map a) {
    return ApiaryCard(
      apiary: a,
      hives: hives.where((h) => h['apiary'] == a['id']).toList(),
      devices: devices,
      onAddHive: () => addHive(a['id']),
      onEditApiary: () => editApiary(a),
      onDeleteApiary: () => deleteApiary(a),
      onEditHive: editHive,
      onAddDevice: addDevice,
      onDeleteHive: deleteHive,
      onSimulateHive: simulateHive,
      onDeleteDevice: deleteDevice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = loading
        ? 'Memuat data…'
        : '${apiaries.length} apiary • ${hives.length} sarang • ${devices.length} alat IoT';

    return Scaffold(
      backgroundColor: BeeColors.forestDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ManageHeader(summary: summary, onAddApiary: addApiary),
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
                            backgroundColor: Colors.white,
                            onRefresh: load,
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
                                if (apiaries.isEmpty && error == null)
                                  EmptyApiaries(onAdd: addApiary)
                                else if (isWide)
                                  for (var i = 0; i < apiaries.length; i += 2)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _buildApiaryCard(
                                              apiaries[i] as Map),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: i + 1 < apiaries.length
                                              ? _buildApiaryCard(
                                                  apiaries[i + 1] as Map)
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    )
                                else
                                  for (final a in apiaries)
                                    _buildApiaryCard(a as Map),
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
