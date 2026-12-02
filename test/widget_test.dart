import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/features/auth/widgets/beehive_honey_panel.dart';
import 'package:flutter_application_1/features/home/widgets/alerts_card.dart';
import 'package:flutter_application_1/features/home/widgets/audio_ai_info.dart';
import 'package:flutter_application_1/features/home/widgets/audio_card.dart';
import 'package:flutter_application_1/features/home/widgets/home_header.dart';
import 'package:flutter_application_1/features/home/widgets/line_chart_card.dart';
import 'package:flutter_application_1/features/home/widgets/metric_card.dart';
import 'package:flutter_application_1/features/manage/widgets/apiary_card.dart';

void main() {
  testWidgets('BeeApp renders login screen and navigates to register',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BeeApp());
    await tester.pump();

    expect(find.byType(BeehiveHoneyPanel), findsOneWidget);
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    final registerBtn = find.text('Belum punya akun? Daftar');
    expect(registerBtn, findsOneWidget);

    await tester.ensureVisible(registerBtn);
    await tester.pump();
    await tester.tap(registerBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Buat akun baru'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsOneWidget);
  });

  testWidgets('BeeApp renders BeehiveHoneyPanel on mobile viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BeeApp());
    await tester.pump();

    expect(find.byType(BeehiveHoneyPanel), findsOneWidget);
    expect(find.text('Selamat datang'), findsOneWidget);
  });

  testWidgets('Home and Manage widgets render without overflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                HomeHeader(
                  userName: 'Wildan',
                  hiveCount: 2,
                  onManage: () {},
                  onLogout: () {},
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          MetricCard(
                            label: 'Suhu',
                            value: '34.5',
                            unit: '°C',
                            icon: Icons.thermostat_rounded,
                          ),
                          SizedBox(width: 10),
                          MetricCard(
                            label: 'Kelembapan',
                            value: '62.0',
                            unit: '%',
                            icon: Icons.water_drop_rounded,
                          ),
                          SizedBox(width: 10),
                          MetricCard(
                            label: 'Berat',
                            value: '18.2',
                            unit: 'kg',
                            icon: Icons.scale_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const AlertsCard(alerts: ['Suhu melebihi batas']),
                      const SizedBox(height: 14),
                      AudioCard(
                        audio: const {
                          'label': 'healthy',
                          'status': 'done',
                          'confidence': 0.94,
                        },
                        onOpenHistory: () {},
                      ),
                      const SizedBox(height: 14),
                      const LineChartCard(
                        title: 'Grafik Suhu Sarang',
                        values: [32.1, 33.4, 34.0, 34.5],
                        unit: ' °C',
                      ),
                    ],
                  ),
                ),
                ApiaryCard(
                  apiary: const {
                    'id': 'a1',
                    'name': 'Kebun Utara',
                    'location': 'Bandung',
                    'description': 'Dekat kebun kaliandra',
                  },
                  hives: const [
                    {
                      'id': 'h1',
                      'name': 'Sarang 1',
                      'status': 'active',
                      'species': 'apis_mellifera',
                      'hiveType': 'langstroth',
                      'frameCount': 8,
                      'queenStatus': 'present',
                      'notes': 'Sehat',
                    },
                  ],
                  devices: const [
                    {
                      'id': 'd1',
                      'hive': 'h1',
                      'name': 'ESP32-1',
                      'lastSeenAt': '2026-11-25T00:00:00Z',
                    },
                  ],
                  onAddHive: () {},
                  onEditApiary: () {},
                  onDeleteApiary: () {},
                  onEditHive: (_) {},
                  onAddDevice: (_) {},
                  onDeleteHive: (_) {},
                  onDeleteDevice: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Halo, Wildan'), findsOneWidget);
    expect(find.text('Koloni sehat'), findsOneWidget);
    expect(find.text('94%'), findsOneWidget);
    expect(find.text('Riwayat & Gelombang Suara AI'), findsOneWidget);
    expect(find.text('Kebun Utara'), findsOneWidget);
    expect(find.text('Sarang 1'), findsOneWidget);
    expect(find.text('Apis mellifera'), findsOneWidget);
  });

  test('extractWavWaveform returns normalized peaks for valid PCM WAV', () {
    // Build minimal 44-byte WAV header + 8 bytes (4 16-bit samples)
    final bd = ByteData(52);
    final bytes = bd.buffer.asUint8List();
    bytes.setRange(0, 4, 'RIFF'.codeUnits);
    bd.setUint32(4, 44, Endian.little);
    bytes.setRange(8, 12, 'WAVE'.codeUnits);
    bytes.setRange(12, 16, 'fmt '.codeUnits);
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, 1, Endian.little); // PCM
    bd.setUint16(22, 1, Endian.little); // mono
    bd.setUint32(24, 8000, Endian.little);
    bd.setUint32(28, 16000, Endian.little);
    bd.setUint16(32, 2, Endian.little);
    bd.setUint16(34, 16, Endian.little);
    bytes.setRange(36, 40, 'data'.codeUnits);
    bd.setUint32(40, 8, Endian.little);
    bd.setInt16(44, 1000, Endian.little);
    bd.setInt16(46, -2000, Endian.little);
    bd.setInt16(48, 4000, Endian.little);
    bd.setInt16(50, -8000, Endian.little);

    final wave = extractWavWaveform(bytes, bars: 4);
    expect(wave.length, 4);
    expect(wave.last, 1.0);
  });
}
