import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Header khusus Web Dashboard Admin dengan aksen alami & bebas animasi.
class AdminHeader extends StatelessWidget {
  final String userName;
  final VoidCallback onOpenUserMode;
  final VoidCallback onRefresh;
  final VoidCallback onLogout;

  const AdminHeader({
    super.key,
    required this.userName,
    required this.onOpenUserMode,
    required this.onRefresh,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final name = userName.trim().isEmpty ? 'Admin' : userName.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: const BoxDecoration(gradient: BeeDecorations.headerGradient),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(24),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withAlpha(45)),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: BeeColors.beeYellow,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Dashboard Admin',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: BeeColors.beeYellow.withAlpha(36),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: BeeColors.beeYellow.withAlpha(110)),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: BeeColors.beeYellow,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Masuk sebagai $name • Kontrol sistem Bee Monitor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withAlpha(205),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          BeePillButton(
            label: 'Mode Peternak',
            icon: Icons.hive_outlined,
            onPressed: onOpenUserMode,
            backgroundColor: Colors.white,
            foregroundColor: BeeColors.forestDark,
          ),
          const SizedBox(width: 8),
          _HeaderIconBtn(
            tooltip: 'Muat ulang',
            icon: Icons.refresh_rounded,
            onTap: onRefresh,
          ),
          const SizedBox(width: 8),
          _HeaderIconBtn(
            tooltip: 'Keluar',
            icon: Icons.logout_rounded,
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withAlpha(48)),
        ),
        child: BeePressable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
