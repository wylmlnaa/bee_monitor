import 'package:flutter/material.dart';

/// Palet alami modern: hijau hutan tenang, batu hangat, dan aksen madu organik.
class BeeColors {
  BeeColors._();

  // Warna utama alami (Botanical Forest & Natural Honey)
  static const Color forestDark = Color(0xFF173326);
  static const Color forest = Color(0xFF234937);
  static const Color forestSoft = Color(0xFFE7EFEA);

  static const Color honeyGlow = Color(0xFFEAB33B);
  static const Color honey = Color(0xFFD6931E);
  static const Color honeyDeep = Color(0xFFB57610);
  static const Color honeyLight = Color(0xFFF3D58D);
  static const Color beeYellow = Color(0xFFF7D774);

  // Teks & aksen gelap (Charcoal Forest)
  static const Color brownDark = Color(0xFF1A251F);
  static const Color brown = Color(0xFF22332A);
  static const Color brownMuted = Color(0xFF5E6D63);

  // Permukaan & kartu (Natural Stone / Oat)
  static const Color surface = Color(0xFFF4F5F0);
  static const Color cream = Color(0xFFFAFBF8);
  static const Color field = Color(0xFFEDF1EC);
  static const Color cardBorder = Color(0xFFE0E4DC);
  static const Color shadow = Color(0x0E173326);

  // Error
  static const Color errorBg = Color(0xFFFDECEB);
  static const Color errorFg = Color(0xFFB83227);

  // Status sarang
  static const Color statusActive = Color(0xFF217A4B);
  static const Color statusWeak = Color(0xFFC97A10);
  static const Color statusInactive = Color(0xFF7B857E);

  // Aksen metrik & kartu
  static const Color tempAccent = Color(0xFFD95D24);
  static const Color tempSoft = Color(0xFFFFEFE7);
  static const Color humidAccent = Color(0xFF1B76A6);
  static const Color humidSoft = Color(0xFFE6F3FA);
  static const Color weightAccent = Color(0xFF217A4B);
  static const Color weightSoft = Color(0xFFE7F6ED);
  static const Color okSoft = Color(0xFFE7F6ED);
  static const Color warnSoft = Color(0xFFFEF4E0);
}

/// Dekorasi siap pakai agar kartu dan header alami dan konsisten.
class BeeDecorations {
  BeeDecorations._();

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [BeeColors.forestDark, BeeColors.forest],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [BeeColors.forest, BeeColors.forestDark],
  );

  static BoxDecoration card({
    Color color = Colors.white,
    Color borderColor = BeeColors.cardBorder,
    double radius = 20,
    bool elevated = true,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.1),
      boxShadow: elevated
          ? const [
              BoxShadow(
                color: BeeColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ]
          : null,
    );
  }
}
