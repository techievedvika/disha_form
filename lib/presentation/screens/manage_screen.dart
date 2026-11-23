import 'package:flutter/material.dart';
import '../../data/models/user_session_model.dart';
import '../../service/session_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import 'departments_screen.dart';
import 'users_screen.dart';
import 'rights_screen.dart';
import 'company_screen.dart';

/// Manage tab: only the entries the person has a right for.
class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionService.current!;

    final entries = <({IconData icon, String title, String subtitle, Widget page})>[
      if (s.has(Rights.departmentManage))
        (
        icon: Icons.account_tree_outlined,
        title: 'Departments',
        subtitle: 'Create, rename, switch off',
        page: const DepartmentsScreen(),
        ),
      if (s.hasAny(const [Rights.userCreate, Rights.userManage]))
        (
        icon: Icons.group_outlined,
        title: 'Users',
        subtitle: 'Add people, set departments and passwords',
        page: const UsersScreen(),
        ),
      if (s.has(Rights.rightsManage))
        (
        icon: Icons.tune,
        title: 'Rights',
        subtitle: 'Choose who can create forms and more',
        page: const RightsScreen(),
        ),
      // Company is added in the next step
    ];

    return Scaffold(
      appBar: const CustomAppBar(title: 'Manage'),
      body: entries.isEmpty
          ? const Center(child: Text('Nothing to manage yet'))
          : ListView(
        padding: const EdgeInsets.all(16),
        children: entries
            .map((e) => Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            leading: Icon(e.icon),
            title: Text(e.title),
            subtitle: Text(e.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.page)),
          ),
        ))
            .toList(),
      ),
    );
  }
}