import 'package:flutter/material.dart';

import '../theme/bee_colors.dart';

/// Dekorasi kolom input bertema alami modern.
InputDecoration beeInputDecoration(
  String label,
  IconData icon, {
  Widget? suffix,
  Color fillColor = Colors.white,
  String? hintText,
}) {
  const radius = BorderRadius.all(Radius.circular(14));
  const enabled = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: BeeColors.cardBorder, width: 1.2),
  );
  return InputDecoration(
    labelText: label,
    hintText: hintText,
    hintStyle: TextStyle(color: BeeColors.brownMuted.withAlpha(140)),
    prefixIcon: Padding(
      padding: const EdgeInsets.only(left: 14, right: 10),
      child: Icon(icon, size: 20),
    ),
    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    suffixIcon: suffix,
    filled: true,
    fillColor: fillColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: enabled,
    enabledBorder: enabled,
    focusedBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: BeeColors.forest, width: 1.8),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: BeeColors.errorFg, width: 1.5),
    ),
    prefixIconColor: BeeColors.brownMuted,
    suffixIconColor: BeeColors.brownMuted,
    labelStyle: const TextStyle(
      color: BeeColors.brownMuted,
      fontWeight: FontWeight.w500,
    ),
    floatingLabelStyle: const TextStyle(
      color: BeeColors.forestDark,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Pembungkus interaktif bersih tanpa animasi berlebihan.
class BeePressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const BeePressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        splashColor: BeeColors.forest.withAlpha(32),
        highlightColor: BeeColors.forest.withAlpha(18),
        child: child,
      ),
    );
  }
}

/// Kotak pesan error modern.
class BeeErrorBox extends StatelessWidget {
  final String message;
  const BeeErrorBox(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: BeeColors.errorBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BeeColors.errorFg.withAlpha(70), width: 1.1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: BeeColors.errorFg.withAlpha(24),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.error_outline_rounded,
                size: 18, color: BeeColors.errorFg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                message,
                style: const TextStyle(
                  color: BeeColors.errorFg,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol utama hijau hutan alami dengan teks putih bersih.
class BeePrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool loading;
  final VoidCallback? onPressed;

  const BeePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = loading || onPressed == null;
    const radius = BorderRadius.all(Radius.circular(14));

    return Opacity(
      opacity: disabled ? 0.6 : 1.0,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: BeeDecorations.primaryButtonGradient,
          borderRadius: radius,
          boxShadow: disabled
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x28173326),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: BeePressable(
          onTap: disabled ? null : onPressed,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 19, color: BeeColors.beeYellow),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder tonal lembut.
class BeeSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const BeeSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    const radius = BorderRadius.all(Radius.circular(14));

    return Opacity(
      opacity: disabled ? 0.55 : 1.0,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(color: BeeColors.cardBorder, width: 1.3),
        ),
        child: BeePressable(
          onTap: onPressed,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: BeeColors.forestDark),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: BeeColors.forestDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol pil kompak untuk aksi cepat di header atau kartu.
class BeePillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  const BeePillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = BeeColors.forestDark,
    this.foregroundColor = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1.1)
            : null,
      ),
      child: BeePressable(
        onTap: onPressed,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: foregroundColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol kembali bersih di atas header.
class BeeBackButton extends StatelessWidget {
  const BeeBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Tooltip(
      message: 'Kembali',
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(30),
          borderRadius: radius,
          border: Border.all(color: Colors.white.withAlpha(55)),
        ),
        child: BeePressable(
          onTap: () => Navigator.of(context).maybePop(),
          borderRadius: radius,
          child: const Center(
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
