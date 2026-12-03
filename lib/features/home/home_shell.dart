import 'package:flutter/material.dart';
import '../../core/session/user_session_model.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../forms/screens/my_forms_screen.dart';
import '../profile/screens/profile_screen.dart';
import '../responses/screens/my_submissions_screen.dart';
import '../team/screens/manage_screen.dart';


/// Home with the floating bottom bar: Forms, Activity, Profile, Settings.
/// Settings (the Manage screens) only shows for people who have something to manage.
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
    final tabs = <({NavItem nav, Widget page})>[
      (
      nav: const NavItem('Forms', Icons.description_outlined, Icons.description),
      page: MyFormsScreen(userId: widget.session.userId),
      ),
      (
      nav: const NavItem('Submission', Icons.history, Icons.history),
      page: const MySubmissionsScreen(),
      ),
      (
      nav: const NavItem('Profile', Icons.person_outline, Icons.person),
      page: const ProfileScreen(),
      ),
      if (widget.session.showManageTab)
        (
        nav: const NavItem('Settings', Icons.settings_outlined, Icons.settings),
        page: const ManageScreen(),
        ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          const AppBackground(),
          Column(
            children: [
              // the tab screens have their own Scaffold: make it see-through so the background shows
              Expanded(
                child: Theme(
                  data: Theme.of(context).copyWith(scaffoldBackgroundColor: Colors.transparent),
                  child: IndexedStack(index: _index, children: tabs.map((t) => t.page).toList()),
                ),
              ),
              FloatingNavBar(
                items: tabs.map((t) => t.nav).toList(),
                index: _index,
                onChanged: (i) => setState(() => _index = i),
              ),
            ],
          ),
        ],
      ),
    );
  }
}