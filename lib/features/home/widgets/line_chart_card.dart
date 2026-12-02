import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

/// Kartu grafik garis melengkung modern dengan interaksi geser/hover untuk melihat waktu & nilai.
class LineChartCard extends StatefulWidget {
  final String title;
  final List<double> values;
  final List<DateTime?> times;
  final bool showDateInTime;
  final String unit;
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final Widget? headerBottom;

  const LineChartCard({
    super.key,
    required this.title,
    required this.values,
    this.times = const [],
    this.showDateInTime = false,
    this.unit = '',
    this.icon = Icons.show_chart_rounded,
    this.accentColor = BeeColors.tempAccent,
    this.softColor = BeeColors.tempSoft,
    this.headerBottom,
  });

  @override
  State<LineChartCard> createState() => _LineChartCardState();
}

class _LineChartCardState extends State<LineChartCard> {
  int? _selectedIndex;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _f(double v) => '${v.toStringAsFixed(1)}${widget.unit}';

  String _fmtTime(int index, {bool forceDate = false}) {
    if (index < 0 || index >= widget.times.length) return '-';
    final t = widget.times[index];
    if (t == null) return '-';
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    if (widget.showDateInTime || forceDate) {
      return '${t.day} ${_months[t.month - 1]} $hh:$mm';
    }
    return '$hh:$mm';
  }

  void _selectAt(double localX, double width) {
    final len = widget.values.length;
    if (len < 2) return;
    const padX = 10.0;
    final usable = (width - padX * 2).clamp(1.0, double.infinity);
    final ratio = ((localX - padX) / usable).clamp(0.0, 1.0);
    final idx = (ratio * (len - 1)).round().clamp(0, len - 1);
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  void didUpdateWidget(covariant LineChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.values.length) {
      _selectedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.values;
    final hasChart = values.length >= 2;
    final lo = hasChart ? values.reduce((a, b) => a < b ? a : b) : 0.0;
    final hi = hasChart ? values.reduce((a, b) => a > b ? a : b) : 0.0;
    final avg =
        hasChart ? values.reduce((a, b) => a + b) / values.length : 0.0;

    final activeIdx = (_selectedIndex != null && _selectedIndex! < values.length)
        ? _selectedIndex!
        : (values.isNotEmpty ? values.length - 1 : null);
    final activeTime = activeIdx != null ? _fmtTime(activeIdx) : '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BeeDecorations.card(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.softColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(widget.icon, color: widget.accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: BeeColors.brownDark,
                  ),
                ),
              ),
              if (activeIdx != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: _selectedIndex != null
                        ? widget.accentColor
                        : BeeColors.forestDark,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    activeTime != '-'
                        ? '${_f(values[activeIdx])} • $activeTime'
                        : _f(values[activeIdx]),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          if (widget.headerBottom != null) ...[
            const SizedBox(height: 12),
            widget.headerBottom!,
          ],
          const SizedBox(height: 16),
          if (!hasChart)
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: BeeColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  'Belum cukup data untuk menampilkan grafik.',
                  style: TextStyle(
                    color: BeeColors.brownMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth = constraints.maxWidth;
                final selIdx = _selectedIndex;

                return Column(
                  children: [
                    SizedBox(
                      height: 175,
                      width: chartWidth,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.precise,
                        onHover: (e) =>
                            _selectAt(e.localPosition.dx, chartWidth),
                        onExit: (_) {
                          if (_selectedIndex != null) {
                            setState(() => _selectedIndex = null);
                          }
                        },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) =>
                              _selectAt(d.localPosition.dx, chartWidth),
                          onHorizontalDragStart: (d) =>
                              _selectAt(d.localPosition.dx, chartWidth),
                          onHorizontalDragUpdate: (d) =>
                              _selectAt(d.localPosition.dx, chartWidth),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _LinePainter(
                                    values,
                                    widget.accentColor,
                                    selectedIndex: selIdx,
                                  ),
                                ),
                              ),
                              if (selIdx != null)
                                _ChartTooltip(
                                  index: selIdx,
                                  total: values.length,
                                  chartWidth: chartWidth,
                                  valueText: _f(values[selIdx]),
                                  timeText: _fmtTime(selIdx, forceDate: true),
                                  accentColor: widget.accentColor,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _fmtTime(0),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: BeeColors.brownMuted,
                          ),
                        ),
                        Text(
                          _fmtTime(values.length ~/ 2),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: BeeColors.brownMuted,
                          ),
                        ),
                        Text(
                          _fmtTime(values.length - 1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: BeeColors.brownMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: BeeColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatPill(label: 'Terendah', value: _f(lo)),
                  _StatPill(label: 'Rata-rata', value: _f(avg)),
                  _StatPill(label: 'Tertinggi', value: _f(hi)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartTooltip extends StatelessWidget {
  final int index;
  final int total;
  final double chartWidth;
  final String valueText;
  final String timeText;
  final Color accentColor;

  const _ChartTooltip({
    required this.index,
    required this.total,
    required this.chartWidth,
    required this.valueText,
    required this.timeText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    const padX = 10.0;
    const tipWidth = 116.0;
    final usable = (chartWidth - padX * 2).clamp(1.0, double.infinity);
    final x = padX + usable * index / (total - 1);
    final left = (x - tipWidth / 2).clamp(0.0, (chartWidth - tipWidth).clamp(0.0, double.infinity));

    return Positioned(
      top: 0,
      left: left,
      width: tipWidth,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: BeeColors.forestDark,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Color(0x24000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                timeText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withAlpha(205),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: BeeColors.brownMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: BeeColors.brownDark,
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> v;
  final Color lineColor;
  final int? selectedIndex;
  _LinePainter(this.v, this.lineColor, {this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    var lo = v.reduce((a, b) => a < b ? a : b);
    var hi = v.reduce((a, b) => a > b ? a : b);
    if (hi - lo < 0.001) {
      lo -= 1;
      hi += 1;
    }
    const padX = 10.0, padTop = 36.0, padBottom = 14.0;
    final w = size.width - padX * 2;
    final h = size.height - padTop - padBottom;

    Offset pt(int i) => Offset(
          padX + w * i / (v.length - 1),
          padTop + h * (1 - (v[i] - lo) / (hi - lo)),
        );

    final grid = Paint()
      ..color = BeeColors.cardBorder
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = padTop + h * i / 2;
      const dash = 5.0;
      const gap = 4.0;
      for (double x = 0; x < size.width; x += dash + gap) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + dash).clamp(0.0, size.width), y),
          grid,
        );
      }
    }

    final line = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 0; i < v.length - 1; i++) {
      final p0 = pt(i);
      final p1 = pt(i + 1);
      final midX = (p0.dx + p1.dx) / 2;
      line.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final area = Path.from(line)
      ..lineTo(pt(v.length - 1).dx, size.height - padBottom)
      ..lineTo(pt(0).dx, size.height - padBottom)
      ..close();
    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withAlpha(80),
          lineColor.withAlpha(8),
        ],
      ).createShader(Rect.fromLTWH(0, padTop, size.width, h));
    canvas.drawPath(area, areaPaint);

    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final focusIdx = (selectedIndex != null && selectedIndex! < v.length)
        ? selectedIndex!
        : v.length - 1;
    final focus = pt(focusIdx);

    if (selectedIndex != null) {
      canvas.drawLine(
        Offset(focus.dx, padTop - 4),
        Offset(focus.dx, size.height - padBottom),
        Paint()
          ..color = BeeColors.forestDark.withAlpha(110)
          ..strokeWidth = 1.5,
      );
    }

    canvas.drawCircle(focus, 10, Paint()..color = lineColor.withAlpha(55));
    canvas.drawCircle(focus, 5.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      focus,
      5.5,
      Paint()
        ..color = BeeColors.brownDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.v != v ||
      old.lineColor != lineColor ||
      old.selectedIndex != selectedIndex;
}
