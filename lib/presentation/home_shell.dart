import 'package:flutter/material.dart';
import '../data/models/user_session_model.dart';
import 'screens/my_forms_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/manage_screen.dart';
import 'screens/my_submissions_screen.dart';

/// Bottom-navigation home. Phase C adds the "Submissions" and "Manage" tabs here.
class HomeShell extends StatefulWidget {
  final UserSession session;
  const HomeShell({super.key, required this.session});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = <({String label, IconData icon, Widget page})>[
      (label: 'Forms', icon: Icons.description_outlined, page: MyFormsScreen(userId: widget.session.userId)),
      (label: 'Profile', icon: Icons.person_outline, page: const ProfileScreen()),
      if (widget.session.showManageTab)
        (label: 'Manage', icon: Icons.settings_outlined, page: const ManageScreen()),
      (label: 'Submissions', icon: Icons.history, page: const MySubmissionsScreen()),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: tabs.map((t) => t.page).toList()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: tabs.map((t) => NavigationDestination(icon: Icon(t.icon), label: t.label)).toList(),
      ),
    );
  }
}