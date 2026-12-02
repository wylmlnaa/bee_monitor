import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';
import 'beehive_honey_panel.dart';

const double _kMobileBannerHeight = 185;

/// Kerangka halaman login & daftar:
/// menampilkan gambar sarang lebah & madu di sebelah form pada layar lebar,
/// dan di bagian atas form pada layar ponsel.
class AuthLayout extends StatelessWidget {
  final Widget child;
  final String subtitle;
  final bool showBack;

  const AuthLayout({
    super.key,
    required this.child,
    this.subtitle = 'Pantau sarang lebah Anda',
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BeeColors.forestDark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          if (isWide) {
            return Row(
              children: [
                Expanded(
                  flex: 5,
                  child: BeehiveHoneyPanel(showBack: showBack),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    height: double.infinity,
                    color: BeeColors.surface,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration:
                      BoxDecoration(gradient: BeeDecorations.headerGradient),
                ),
              ),
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    children: [
                      const SizedBox(
                        width: double.infinity,
                        height: _kMobileBannerHeight,
                        child: BeehiveHoneyPanel(),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(
                              0.0, constraints.maxHeight - _kMobileBannerHeight),
                        ),
                        child: _Sheet(child: child),
                      ),
                    ],
                  ),
                ),
              ),
              if (showBack)
                const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: BeeBackButton(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  final Widget child;
  const _Sheet({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: BeeColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          22, 26, 22, 24 + MediaQuery.of(context).padding.bottom),
      child: child,
    );
  }
}
