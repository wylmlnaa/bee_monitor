import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Header beranda yang ringkas, alami, dan bebas animasi.
class HomeHeader extends StatelessWidget {
  final String userName;
  final int hiveCount;
  final VoidCallback onManage;
  final VoidCallback onLogout;
  final VoidCallback? onOpenAdmin;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.onManage,
    required this.onLogout,
    this.hiveCount = 0,
    this.onOpenAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = userName.trim().isEmpty ? 'Peternak' : userName.trim();
    final subLabel = hiveCount > 0
        ? '$hiveCount sarang terpantau'
        : 'Pantauan kondisi sarang';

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
              Icons.hive_rounded,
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
                Text(
                  'Halo, $displayName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: hiveCount > 0
                            ? const Color(0xFF5EE08D)
                            : BeeColors.beeYellow,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        subLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withAlpha(205),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (onOpenAdmin != null) ...[
            BeePillButton(
              label: 'Admin',
              icon: Icons.admin_panel_settings_outlined,
              onPressed: onOpenAdmin!,
              backgroundColor: BeeColors.beeYellow,
              foregroundColor: BeeColors.forestDark,
            ),
            const SizedBox(width: 8),
          ],
          BeePillButton(
            label: 'Kelola',
            icon: Icons.tune_rounded,
            onPressed: onManage,
            backgroundColor: Colors.white,
            foregroundColor: BeeColors.forestDark,
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Keluar',
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withAlpha(48)),
              ),
              child: BeePressable(
                onTap: onLogout,
                borderRadius: BorderRadius.circular(12),
                child: const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
