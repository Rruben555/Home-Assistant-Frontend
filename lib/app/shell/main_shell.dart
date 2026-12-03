import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../../cores/ui/app_scaffold.dart';
import '../../cores/ui/app_snackbar.dart';
import '../../features/chatbot/chatbot.dart';
import '../../features/chores/chores.dart';
import '../../features/members/members.dart';
import '../../features/profile/profile.dart';
import '../../shared/role/role.dart';
import '../di/injection.dart';

/// Kerangka tab Beranda / Riwayat / Chatbot / Anggota / Profil.
/// Tab Beranda dan Anggota berbeda untuk admin dan anggota biasa.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.dependencies});
  final AppDependencies dependencies;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  Role? _lastRole;

  AppDependencies get _d => widget.dependencies;

  @override
  void initState() {
    super.initState();
    _lastRole = _d.session.role;
    _d.members.addListener(_onMembersChanged);
  }

  @override
  void dispose() {
    _d.members.removeListener(_onMembersChanged);
    super.dispose();
  }

  /// Peran bisa berubah dari perangkat lain (realtime). Beri tahu pengguna, tab ikut menyesuaikan.
  void _onMembersChanged() {
    final before = _lastRole;
    final now = _d.session.role;
    _lastRole = now;
    if (!mounted || before == null || now == null || before == now) return;
    showAppSnack(context, now == Role.admin ? 'Kamu sekarang menjadi admin.' : 'Hak admin kamu telah dicabut.');
  }

  NavigationDestination _dest(IconData icon, IconData active, String label) => NavigationDestination(
        icon: Icon(icon, color: AppColors.textMuted),
        selectedIcon: Icon(active, color: AppColors.primary),
        label: label,
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.dependencies.members,
        builder: (context, _) => _scaffold(),
      );

  Widget _scaffold() {
    final d = widget.dependencies;
    final admin = d.session.isAdmin;
    final tabs = <Widget>[
      admin
          ? AdminHomeScreen(chores: d.chores, members: d.members, family: d.family)
          : MemberHomeScreen(chores: d.chores, members: d.members, family: d.family),
      HistoryScreen(chores: d.chores, members: d.members),
      ChatbotScreen(chatbot: d.chatbot),
      admin ? AdminMembersScreen(members: d.members) : MemberMembersScreen(members: d.members),
      ProfileScreen(auth: d.auth, members: d.members, family: d.family),
    ];
    return AppScaffold(
      showAppBar: false,
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          _dest(Icons.home_outlined, Icons.home, 'Beranda'),
          _dest(Icons.history, Icons.history, 'Riwayat'),
          _dest(Icons.chat_bubble_outline, Icons.chat_bubble, 'Chatbot'),
          _dest(Icons.group_outlined, Icons.group, 'Anggota'),
          _dest(Icons.person_outline, Icons.person, 'Profil'),
        ],
      ),
    );
  }
}
