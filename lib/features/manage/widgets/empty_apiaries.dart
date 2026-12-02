import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

class EmptyApiaries extends StatelessWidget {
  final VoidCallback? onAdd;
  const EmptyApiaries({super.key, this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 30),
      decoration: BeeDecorations.card(radius: 22),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: BeeColors.forestSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_location_alt_outlined,
              size: 34,
              color: BeeColors.forestDark,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada apiary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: BeeColors.brownDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Apiary adalah lokasi tempat sarang lebah Anda berada. '
            'Mulai dengan membuat apiary pertama Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: BeeColors.brownMuted,
            ),
          ),
          if (onAdd != null) ...[
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: BeePrimaryButton(
                label: 'Tambah apiary pertama',
                icon: Icons.add_rounded,
                onPressed: onAdd,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
