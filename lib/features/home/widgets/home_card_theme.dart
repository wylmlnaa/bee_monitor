import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';

/// Membungkus widget lama (AlertsCard, AudioCard) agar Card di dalamnya
/// ikut tampil putih, bersudut bulat, dan berwarna madu.
class HomeCardTheme extends StatelessWidget {
  final Widget child;
  const HomeCardTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: BeeColors.brown,
          onPrimary: BeeColors.beeYellow,
          secondary: BeeColors.honey,
          error: BeeColors.errorFg,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: BeeColors.cardBorder, width: 1.5),
          ),
        ),
      ),
      child: child,
    );
  }
}