import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import '../hive_status.dart';

// ---------------------------------------------------------------------------
// Kerangka dialog modern bertema madu
// ---------------------------------------------------------------------------
class _BeeDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Widget content;
  final List<Widget> actions;
  final double maxWidth;

  const _BeeDialog({
    required this.title,
    required this.content,
    required this.actions,
    this.subtitle,
    this.icon = Icons.hexagon_rounded,
    this.iconBg = BeeColors.field,
    this.iconColor = BeeColors.brownDark,
    this.maxWidth = 440,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: iconColor, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                            color: BeeColors.brownDark,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: BeeColors.brownMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: BeeColors.cardBorder),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
                child: content,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _cancelButton(BuildContext ctx, {String label = 'Batal'}) => TextButton(
      onPressed: () => Navigator.pop(ctx),
      style: TextButton.styleFrom(
        foregroundColor: BeeColors.brownMuted,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );

Widget _okButton(String label, VoidCallback onPressed,
        {bool destructive = false}) =>
    FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: destructive ? BeeColors.errorFg : BeeColors.forestDark,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
      child: Text(label),
    );

const _textStyle =
    TextStyle(color: BeeColors.brownDark, fontWeight: FontWeight.w500);

// ---------------------------------------------------------------------------
// Konfirmasi hapus
// ---------------------------------------------------------------------------
Future<bool> showConfirmDialog(BuildContext context, String text,
    {String confirmLabel = 'Hapus'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => _BeeDialog(
      title: 'Konfirmasi',
      icon: Icons.warning_amber_rounded,
      iconBg: BeeColors.errorBg,
      iconColor: BeeColors.errorFg,
      content: Text(
        text,
        style: const TextStyle(
          color: BeeColors.brownMuted,
          fontSize: 14.5,
          height: 1.45,
        ),
      ),
      actions: [
        _cancelButton(ctx),
        const SizedBox(width: 8),
        _okButton(confirmLabel, () => Navigator.pop(ctx, true),
            destructive: true),
      ],
    ),
  );
  return ok == true;
}

// ---------------------------------------------------------------------------
// Tambah / Edit apiary
// ---------------------------------------------------------------------------
Future<({String name, String location, String description})?> showApiaryDialog(
  BuildContext context, {
  Map? initial,
}) =>
    showDialog<({String name, String location, String description})>(
      context: context,
      builder: (_) => _ApiaryDialog(initial: initial),
    );

class _ApiaryDialog extends StatefulWidget {
  final Map? initial;
  const _ApiaryDialog({this.initial});

  @override
  State<_ApiaryDialog> createState() => _ApiaryDialogState();
}

class _ApiaryDialogState extends State<_ApiaryDialog> {
  late final name = TextEditingController(
      text: widget.initial?['name']?.toString() ?? '');
  late final loc = TextEditingController(
      text: widget.initial?['location']?.toString() ?? '');
  late final desc = TextEditingController(
      text: widget.initial?['description']?.toString() ?? '');

  @override
  void dispose() {
    name.dispose();
    loc.dispose();
    desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return _BeeDialog(
      title: isEdit ? 'Edit apiary' : 'Tambah apiary',
      subtitle: 'Lokasi kumpulan sarang lebah Anda',
      icon: isEdit ? Icons.edit_location_alt_outlined : Icons.add_location_alt_outlined,
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          controller: name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: _textStyle,
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Nama apiary',
            Icons.hexagon_outlined,
            fillColor: BeeColors.surface,
            hintText: 'Mis. Kebun Madu Lembang',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: loc,
          textCapitalization: TextCapitalization.words,
          style: _textStyle,
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Lokasi / Daerah',
            Icons.place_outlined,
            fillColor: BeeColors.surface,
            hintText: 'Mis. Bandung Barat',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: desc,
          maxLines: 2,
          style: _textStyle,
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Deskripsi vegetasi / lingkungan (opsional)',
            Icons.park_outlined,
            fillColor: BeeColors.surface,
            hintText: 'Mis. Dekat kebun kaliandra & mangga',
          ),
        ),
      ]),
      actions: [
        _cancelButton(context),
        const SizedBox(width: 8),
        _okButton(
          isEdit ? 'Perbarui' : 'Simpan',
          () => Navigator.pop(context, (
            name: name.text,
            location: loc.text,
            description: desc.text,
          )),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tambah / Edit sarang lengkap (spesies, tipe kotak, frame, ratu, threshold)
// ---------------------------------------------------------------------------
typedef HiveDialogResult = ({
  String name,
  String status,
  String species,
  String hiveType,
  int frameCount,
  String queenStatus,
  String notes,
  double tempMin,
  double tempMax,
  double humidityMax,
  double weightDropKg,
  bool pairDevice,
  String deviceName,
});

Future<HiveDialogResult?> showHiveDialog(
  BuildContext context, {
  Map? initial,
}) =>
    showDialog<HiveDialogResult>(
      context: context,
      builder: (_) => _HiveDialog(initial: initial),
    );

class _HiveDialog extends StatefulWidget {
  final Map? initial;
  const _HiveDialog({this.initial});

  @override
  State<_HiveDialog> createState() => _HiveDialogState();
}

class _HiveDialogState extends State<_HiveDialog> {
  late final name = TextEditingController(
      text: widget.initial?['name']?.toString() ?? '');
  late final notes = TextEditingController(
      text: widget.initial?['notes']?.toString() ?? '');

  late String status = widget.initial?['status']?.toString() ?? 'active';
  late String species =
      widget.initial?['species']?.toString() ?? 'apis_mellifera';
  late String hiveType =
      widget.initial?['hiveType']?.toString() ?? 'langstroth';
  late int frameCount = (widget.initial?['frameCount'] as num?)?.toInt() ?? 8;
  late String queenStatus =
      widget.initial?['queenStatus']?.toString() ?? 'present';

  late final TextEditingController tempMinCtrl;
  late final TextEditingController tempMaxCtrl;
  late final TextEditingController humidMaxCtrl;
  late final TextEditingController weightDropCtrl;
  late final TextEditingController deviceNameCtrl;

  bool pairDevice = false;
  bool showAdvanced = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initial?['thresholds'] as Map?;
    final def = speciesDefaultThresholds(species);
    tempMinCtrl = TextEditingController(
        text: (t?['tempMin'] ?? def.tempMin).toString());
    tempMaxCtrl = TextEditingController(
        text: (t?['tempMax'] ?? def.tempMax).toString());
    humidMaxCtrl = TextEditingController(
        text: (t?['humidityMax'] ?? def.humidityMax).toString());
    weightDropCtrl = TextEditingController(
        text: (t?['weightDropKg'] ?? def.weightDropKg).toString());
    deviceNameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    name.dispose();
    notes.dispose();
    tempMinCtrl.dispose();
    tempMaxCtrl.dispose();
    humidMaxCtrl.dispose();
    weightDropCtrl.dispose();
    deviceNameCtrl.dispose();
    super.dispose();
  }

  void _onSpeciesSelected(String s) {
    setState(() {
      species = s;
      if (s == 'trigona' && hiveType == 'langstroth') {
        hiveType = 'klanceng_box';
        frameCount = 0;
      }
      if (widget.initial == null) {
        final def = speciesDefaultThresholds(s);
        tempMinCtrl.text = def.tempMin.toString();
        tempMaxCtrl.text = def.tempMax.toString();
        humidMaxCtrl.text = def.humidityMax.toString();
        weightDropCtrl.text = def.weightDropKg.toString();
      }
    });
  }

  double _parse(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? fallback;

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    final def = speciesDefaultThresholds(species);

    return _BeeDialog(
      title: isEdit ? 'Edit sarang' : 'Tambah sarang baru',
      subtitle: 'Lengkapi profil koloni agar analisis AI & sensor akurat',
      icon: Icons.hive_outlined,
      maxWidth: 500,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: name,
            autofocus: !isEdit,
            textCapitalization: TextCapitalization.words,
            style: _textStyle,
            cursorColor: BeeColors.brown,
            decoration: beeInputDecoration(
              'Nama / Kode sarang',
              Icons.hexagon_outlined,
              fillColor: BeeColors.surface,
              hintText: 'Mis. Koloni A1',
            ),
          ),
          const SizedBox(height: 16),

          const _SectionLabel('Spesies Lebah'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final e in hiveSpeciesLabels.entries)
                _ChoicePill(
                  label: e.value,
                  selected: species == e.key,
                  onTap: () => _onSpeciesSelected(e.key),
                ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: hiveTypeLabels.containsKey(hiveType)
                      ? hiveType
                      : 'langstroth',
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  style: const TextStyle(
                    color: BeeColors.brownDark,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: beeInputDecoration(
                    'Tipe kotak',
                    Icons.inventory_2_outlined,
                    fillColor: BeeColors.surface,
                  ),
                  items: [
                    for (final e in hiveTypeLabels.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) =>
                      setState(() => hiveType = v ?? 'langstroth'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Container(
                  height: 58,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: BeeColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BeeColors.cardBorder, width: 1.3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Jumlah Frame',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: BeeColors.brownMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _StepIconBtn(
                            icon: Icons.remove_rounded,
                            onTap: frameCount > 0
                                ? () => setState(() => frameCount--)
                                : null,
                          ),
                          Text(
                            '$frameCount',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: BeeColors.brownDark,
                            ),
                          ),
                          _StepIconBtn(
                            icon: Icons.add_rounded,
                            onTap: frameCount < 40
                                ? () => setState(() => frameCount++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _SectionLabel('Status Sarang & Kondisi Ratu'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final e in hiveStatusLabels.entries)
                _StatusChoiceChip(
                  label: e.value,
                  color: hiveStatusColor(e.key),
                  selected: status == e.key,
                  onTap: () => setState(() => status = e.key),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final e in queenStatusLabels.entries)
                _StatusChoiceChip(
                  label: e.value,
                  color: queenStatusColor(e.key),
                  selected: queenStatus == e.key,
                  onTap: () => setState(() => queenStatus = e.key),
                ),
            ],
          ),
          const SizedBox(height: 14),

          TextField(
            controller: notes,
            maxLines: 2,
            style: _textStyle,
            cursorColor: BeeColors.brown,
            decoration: beeInputDecoration(
              'Catatan koloni (opsional)',
              Icons.notes_rounded,
              fillColor: BeeColors.surface,
              hintText: 'Mis. Hasil pemecahan koloni minggu lalu',
            ),
          ),
          const SizedBox(height: 14),

          // Ambang batas sensor kustom
          Container(
            decoration: BoxDecoration(
              color: BeeColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BeeColors.cardBorder),
            ),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => showAdvanced = !showAdvanced),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.tune_rounded,
                            size: 18, color: BeeColors.brownDark),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Ambang batas peringatan sensor',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: BeeColors.brownDark,
                            ),
                          ),
                        ),
                        Text(
                          '${tempMinCtrl.text}-${tempMaxCtrl.text}°C',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: BeeColors.brownMuted,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          showAdvanced
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: BeeColors.brownDark,
                        ),
                      ],
                    ),
                  ),
                ),
                if (showAdvanced)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SmallNumField(
                                ctrl: tempMinCtrl,
                                label: 'Suhu Min (°C)',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SmallNumField(
                                ctrl: tempMaxCtrl,
                                label: 'Suhu Maks (°C)',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _SmallNumField(
                                ctrl: humidMaxCtrl,
                                label: 'Lembap Maks (%)',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SmallNumField(
                                ctrl: weightDropCtrl,
                                label: 'Berat Turun (kg)',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          if (!isEdit) ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: BeeColors.field.withAlpha(150),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: BeeColors.cardBorder),
              ),
              child: SwitchListTile.adaptive(
                value: pairDevice,
                onChanged: (v) => setState(() => pairDevice = v),
                activeThumbColor: BeeColors.brownDark,
                activeTrackColor: BeeColors.honey,
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                secondary: const Icon(Icons.sensors_rounded,
                    color: BeeColors.brownDark),
                title: const Text(
                  'Langsung hubungkan alat IoT',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: BeeColors.brownDark,
                  ),
                ),
                subtitle: const Text(
                  'Buat device key ESP32 tepat setelah sarang disimpan',
                  style: TextStyle(fontSize: 11.5, color: BeeColors.brownMuted),
                ),
              ),
            ),
            if (pairDevice) ...[
              const SizedBox(height: 10),
              TextField(
                controller: deviceNameCtrl,
                decoration: beeInputDecoration(
                  'Nama alat IoT (opsional)',
                  Icons.memory_rounded,
                  hintText: 'Mis. ESP32-Sarang-1',
                ),
              ),
            ],
          ],
        ],
      ),
      actions: [
        _cancelButton(context),
        const SizedBox(width: 8),
        _okButton(
          isEdit ? 'Perbarui' : 'Simpan Sarang',
          () => Navigator.pop(context, (
            name: name.text,
            status: status,
            species: species,
            hiveType: hiveType,
            frameCount: frameCount,
            queenStatus: queenStatus,
            notes: notes.text,
            tempMin: _parse(tempMinCtrl, def.tempMin),
            tempMax: _parse(tempMaxCtrl, def.tempMax),
            humidityMax: _parse(humidMaxCtrl, def.humidityMax),
            weightDropKg: _parse(weightDropCtrl, def.weightDropKg),
            pairDevice: pairDevice,
            deviceName: deviceNameCtrl.text,
          )),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        color: BeeColors.brownMuted,
      ),
    );
  }
}

class _StepIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: onTap == null ? Colors.transparent : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: onTap == null
                ? BeeColors.cardBorder.withAlpha(100)
                : BeeColors.cardBorder,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? BeeColors.brownMuted : BeeColors.brownDark,
        ),
      ),
    );
  }
}

class _SmallNumField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  const _SmallNumField({required this.ctrl, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: BeeColors.brownDark,
      ),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BeeColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BeeColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BeeColors.brownDark, width: 1.8),
        ),
        labelStyle:
            const TextStyle(fontSize: 11.5, color: BeeColors.brownMuted),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? BeeColors.forestDark : BeeColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? BeeColors.forestDark : BeeColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : BeeColors.brownDark,
          ),
        ),
      ),
    );
  }
}

class _StatusChoiceChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChoiceChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BeePressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? BeeColors.forestDark : BeeColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? BeeColors.forestDark : BeeColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7.5,
              height: 7.5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : BeeColors.brownDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Nama alat IoT
// ---------------------------------------------------------------------------
Future<String?> showDeviceNameDialog(BuildContext context, String hiveName) =>
    showDialog<String>(
      context: context,
      builder: (_) => _DeviceNameDialog(hiveName: hiveName),
    );

class _DeviceNameDialog extends StatefulWidget {
  final String hiveName;
  const _DeviceNameDialog({required this.hiveName});

  @override
  State<_DeviceNameDialog> createState() => _DeviceNameDialogState();
}

class _DeviceNameDialogState extends State<_DeviceNameDialog> {
  final name = TextEditingController(text: 'ESP32-1');

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BeeDialog(
      title: 'Alat di "${widget.hiveName}"',
      subtitle: 'ESP32 / mikrokontroler sensor & mikrofon sarang',
      icon: Icons.sensors_rounded,
      content: TextField(
        controller: name,
        autofocus: true,
        style: _textStyle,
        cursorColor: BeeColors.brown,
        decoration: beeInputDecoration(
          'Nama alat',
          Icons.memory_rounded,
          fillColor: BeeColors.surface,
        ),
      ),
      actions: [
        _cancelButton(context),
        const SizedBox(width: 8),
        _okButton('Daftarkan', () => Navigator.pop(context, name.text)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Device key (tampil sekali)
// ---------------------------------------------------------------------------
Future<void> showDeviceKeyDialog(BuildContext context, String deviceKey) =>
    showDialog<void>(
      context: context,
      builder: (_) => _DeviceKeyDialog(deviceKey: deviceKey),
    );

class _DeviceKeyDialog extends StatefulWidget {
  final String deviceKey;
  const _DeviceKeyDialog({required this.deviceKey});

  @override
  State<_DeviceKeyDialog> createState() => _DeviceKeyDialogState();
}

class _DeviceKeyDialogState extends State<_DeviceKeyDialog> {
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    return _BeeDialog(
      title: 'Device key',
      subtitle: 'Simpan token ini ke firmware ESP32 Anda',
      icon: Icons.key_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Salin dan simpan sekarang. Key ini hanya tampil sekali. '
            'Masukkan ke alat IoT sebagai header x-device-key.',
            style: TextStyle(
              color: BeeColors.brownMuted,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: BeeColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BeeColors.cardBorder),
            ),
            child: SelectableText(
              widget.deviceKey,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: BeeColors.brownDark,
              ),
            ),
          ),
        ],
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: widget.deviceKey));
            setState(() => copied = true);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor:
                copied ? BeeColors.statusActive : BeeColors.brownDark,
            side: BorderSide(
              color: copied ? BeeColors.statusActive : BeeColors.cardBorder,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(copied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
          label: Text(copied ? 'Tersalin' : 'Salin',
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        _okButton('Selesai', () => Navigator.pop(context)),
      ],
    );
  }
}
