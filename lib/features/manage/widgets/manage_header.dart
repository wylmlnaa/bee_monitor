import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Header halaman kelola yang ringkas, alami, dan bebas animasi.
class ManageHeader extends StatelessWidget {
  final String summary;
  final VoidCallback? onAddApiary;

  const ManageHeader({
    super.key,
    required this.summary,
    this.onAddApiary,
  });

  @override
  Widget build(BuildContext context) {
    final canBack = Navigator.of(context).canPop();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: const BoxDecoration(gradient: BeeDecorations.headerGradient),
      child: Row(
        children: [
          if (canBack) ...[
            const BeeBackButton(),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Kelola sarang',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withAlpha(205),
                  ),
                ),
              ],
            ),
          ),
          if (onAddApiary != null) ...[
            const SizedBox(width: 10),
            BeePillButton(
              label: 'Tambah apiary',
              icon: Icons.add_rounded,
              onPressed: onAddApiary!,
              backgroundColor: Colors.white,
              foregroundColor: BeeColors.forestDark,
            ),
          ],
        ],
      ),
    );
  }
}
