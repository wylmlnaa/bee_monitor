import 'package:flutter/material.dart';

import '../../core/services/api.dart';
import '../../core/theme/bee_colors.dart';
import '../../core/widgets/bee_form_kit.dart';
import '../../core/widgets/bee_snackbar.dart';
import '../auth/login_page.dart';
import '../home/home_page.dart';
import '../manage/widgets/manage_dialogs.dart';
import 'widgets/admin_header.dart';
import 'widgets/admin_hives_tab.dart';
import 'widgets/admin_overview_tab.dart';
import 'widgets/admin_users_tab.dart';

/// Web Dashboard Admin: monitoring global, manajemen user, dan seluruh sarang.
class AdminDashboardPage extends StatefulWidget {
  final String userName;
  final String? currentUserId;

  const AdminDashboardPage({
    super.key,
    required this.userName,
    this.currentUserId,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _tab = 0; // 0: Ringkasan, 1: Pengguna, 2: Semua Sarang
  bool _loading = true;
  String? _error;

  Map<String, dynamic> _overview = {};
  List<dynamic> _users = [];
  List<dynamic> _hives = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await Future.wait([
        Api.get('/admin/overview'),
        Api.get('/admin/users'),
        Api.get('/admin/hives'),
      ]);
      _overview = Map<String, dynamic>.from(res[0] as Map);
      _users = res[1] as List;
      _hives = res[2] as List;
    } catch (e) {
      _error = _msg(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _changeRole(Map user, String newRole) async {
    final ok = await showConfirmDialog(
      context,
      'Ubah role "${user['name']}" menjadi ${newRole.toUpperCase()}?',
    );
    if (!ok) return;
    try {
      await Api.put('/admin/users/${user['id']}/role', {'role': newRole});
      if (!mounted) return;
      showBeeSnack(context, 'Role ${user['name']} diperbarui');
      await _load();
    } catch (e) {
      if (mounted) {
        showBeeSnack(context, _msg(e), icon: Icons.error_outline_rounded);
      }
    }
  }

  Future<void> _deleteUser(Map user) async {
    final ok = await showConfirmDialog(
      context,
      'Hapus pengguna "${user['name']}" beserta seluruh apiary, sarang, dan data sensornya?',
    );
    if (!ok) return;
    try {
      await Api.delete('/admin/users/${user['id']}');
      if (!mounted) return;
      showBeeSnack(context, 'Pengguna ${user['name']} dihapus');
      await _load();
    } catch (e) {
      if (mounted) {
        showBeeSnack(context, _msg(e), icon: Icons.error_outline_rounded);
      }
    }
  }

  Future<void> _simulateHive(Map hive) async {
    final ok = await showConfirmDialog(
      context,
      'Isi ulang data simulasi sensor & suara AI untuk "${hive['name']}"?',
    );
    if (!ok) return;
    try {
      await Api.post('/hives/${hive['id']}/simulate', {});
      if (!mounted) return;
      showBeeSnack(context, 'Data simulasi "${hive['name']}" dibuat');
      await _load();
    } catch (e) {
      if (mounted) {
        showBeeSnack(context, _msg(e), icon: Icons.error_outline_rounded);
      }
    }
  }

  Future<void> _deleteHive(Map hive) async {
    final ok = await showConfirmDialog(
      context,
      'Hapus sarang "${hive['name']}"?',
    );
    if (!ok) return;
    try {
      await Api.delete('/hives/${hive['id']}');
      if (!mounted) return;
      showBeeSnack(context, 'Sarang "${hive['name']}" dihapus');
      await _load();
    } catch (e) {
      if (mounted) {
        showBeeSnack(context, _msg(e), icon: Icons.error_outline_rounded);
      }
    }
  }

  void _openUserMode() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomePage(
          userName: widget.userName,
          userRole: 'admin',
          userId: widget.currentUserId,
        ),
      ),
    );
  }

  void _logout() {
    Api.token = null;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BeeColors.forestDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AdminHeader(
              userName: widget.userName,
              onOpenUserMode: _openUserMode,
              onRefresh: _load,
              onLogout: _logout,
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: BeeColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                clipBehavior: Clip.antiAlias,
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: BeeColors.forestDark,
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;
                          final hPad = isWide ? 24.0 : 16.0;

                          return RefreshIndicator(
                            color: BeeColors.forestDark,
                            backgroundColor: Colors.white,
                            onRefresh: _load,
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                hPad,
                                20,
                                hPad,
                                28 + MediaQuery.of(context).padding.bottom,
                              ),
                              children: [
                                if (_error != null) ...[
                                  BeeErrorBox(_error!),
                                  const SizedBox(height: 14),
                                ],
                                _AdminTabBar(
                                  selectedIndex: _tab,
                                  userCount: _users.length,
                                  hiveCount: _hives.length,
                                  onSelect: (i) => setState(() => _tab = i),
                                ),
                                const SizedBox(height: 16),
                                if (_tab == 0)
                                  AdminOverviewTab(
                                    overview: _overview,
                                    isWide: isWide,
                                  )
                                else if (_tab == 1)
                                  AdminUsersTab(
                                    users: _users,
                                    currentUserId: widget.currentUserId,
                                    onChangeRole: _changeRole,
                                    onDeleteUser: _deleteUser,
                                  )
                                else
                                  AdminHivesTab(
                                    hives: _hives,
                                    onSimulate: _simulateHive,
                                    onDelete: _deleteHive,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminTabBar extends StatelessWidget {
  final int selectedIndex;
  final int userCount;
  final int hiveCount;
  final void Function(int) onSelect;

  const _AdminTabBar({
    required this.selectedIndex,
    required this.userCount,
    required this.hiveCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Icons.dashboard_outlined, 'Ringkasan Global'),
      (Icons.group_outlined, 'Pengguna ($userCount)'),
      (Icons.hive_outlined, 'Semua Sarang ($hiveCount)'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            BeePressable(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: selectedIndex == i
                      ? BeeColors.forestDark
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selectedIndex == i
                        ? BeeColors.forestDark
                        : BeeColors.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tabs[i].$1,
                      size: 16,
                      color: selectedIndex == i
                          ? Colors.white
                          : BeeColors.brownDark,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      tabs[i].$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selectedIndex == i
                            ? Colors.white
                            : BeeColors.brownDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
