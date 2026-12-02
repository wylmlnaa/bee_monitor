import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Tab manajemen pengguna untuk Admin: cari, ubah role, dan hapus akun.
class AdminUsersTab extends StatefulWidget {
  final List<dynamic> users;
  final String? currentUserId;
  final void Function(Map user, String newRole) onChangeRole;
  final void Function(Map user) onDeleteUser;

  const AdminUsersTab({
    super.key,
    required this.users,
    required this.currentUserId,
    required this.onChangeRole,
    required this.onDeleteUser,
  });

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.users.where((u) {
      if (q.isEmpty) return true;
      final name = (u['name'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      return name.contains(q) || email.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: beeInputDecoration(
            'Cari nama atau email pengguna...',
            Icons.search_rounded,
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BeeDecorations.card(radius: 18),
            child: const Center(
              child: Text(
                'Tidak ada pengguna yang cocok.',
                style: TextStyle(color: BeeColors.brownMuted),
              ),
            ),
          )
        else
          for (final u in filtered) ...[
            _UserCard(
              user: u as Map,
              isSelf: u['id'] == widget.currentUserId,
              onChangeRole: (role) => widget.onChangeRole(u, role),
              onDelete: () => widget.onDeleteUser(u),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map user;
  final bool isSelf;
  final void Function(String role) onChangeRole;
  final VoidCallback onDelete;

  const _UserCard({
    required this.user,
    required this.isSelf,
    required this.onChangeRole,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final role = (user['role'] ?? 'user').toString();
    final isAdmin = role == 'admin';
    final name = (user['name'] ?? '-').toString();
    final email = (user['email'] ?? '-').toString();
    final apiaryCount = (user['apiaryCount'] as num?)?.toInt() ?? 0;
    final hiveCount = (user['hiveCount'] as num?)?.toInt() ?? 0;
    final deviceCount = (user['deviceCount'] as num?)?.toInt() ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BeeDecorations.card(radius: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isAdmin ? BeeColors.warnSoft : BeeColors.forestSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isAdmin
                      ? Icons.shield_outlined
                      : Icons.person_outline_rounded,
                  color: isAdmin ? BeeColors.brownDark : BeeColors.forestDark,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BeeColors.brownDark,
                        ),
                      ),
                      if (isSelf) ...[
                        const SizedBox(width: 6),
                        const Text(
                          '(Anda)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: BeeColors.forest,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: BeeColors.brownMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$apiaryCount apiary • $hiveCount sarang • $deviceCount IoT',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: BeeColors.brownMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      isAdmin ? BeeColors.warnSoft : BeeColors.forestSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isAdmin ? 'ADMIN' : 'USER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isAdmin ? BeeColors.brownDark : BeeColors.forestDark,
                  ),
                ),
              ),
              if (!isSelf) ...[
                const SizedBox(width: 8),
                BeePressable(
                  onTap: () => onChangeRole(isAdmin ? 'user' : 'admin'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: BeeColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: BeeColors.cardBorder),
                    ),
                    child: Text(
                      isAdmin ? 'Jadikan User' : 'Jadikan Admin',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: BeeColors.brownDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message: 'Hapus pengguna',
                  child: BeePressable(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: BeeColors.errorBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: BeeColors.errorFg,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
