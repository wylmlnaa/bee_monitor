import 'package:flutter/material.dart';

import 'bee_painters.dart';

/// Lapisan animasi lebah yang beterbangan. Isi area induknya.
class FlyingBees extends StatefulWidget {
  final List<BeeSpec> bees;
  const FlyingBees({super.key, this.bees = beeSwarm});

  @override
  State<FlyingBees> createState() => _FlyingBeesState();
}

class _FlyingBeesState extends State<FlyingBees>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void initState() {
    super.initState();
    _fly.repeat();
  }

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(painter: BeesPainter(_fly, widget.bees)),
      ),
    );
  }
}