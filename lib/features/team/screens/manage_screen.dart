// import 'package:flutter/material.dart';
// import '../../data/models/user_session_model.dart';
// import '../../service/session_service.dart';
// import '../widgets/normal_widgets/custom_appbar.dart';
// import 'departments_screen.dart';
// import 'users_screen.dart';
// import 'rights_screen.dart';
// import 'company_screen.dart';
//
// /// Manage tab: only the entries the person has a right for.
// class ManageScreen extends StatelessWidget {
//   const ManageScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final s = SessionService.current!;
//
//     final entries = <({IconData icon, String title, String subtitle, Widget page})>[
//       if (s.has(Rights.departmentManage))
//         (
//         icon: Icons.account_tree_outlined,
//         title: 'Departments',
//         subtitle: 'Create, rename, switch off',
//         page: const DepartmentsScreen(),
//         ),
//       if (s.hasAny(const [Rights.userCreate, Rights.userManage]))
//         (
//         icon: Icons.group_outlined,
//         title: 'Users',
//         subtitle: 'Add people, set departments and passwords',
//         page: const UsersScreen(),
//         ),
//       if (s.has(Rights.rightsManage))
//         (
//         icon: Icons.tune,
//         title: 'Rights',
//         subtitle: 'Choose who can create forms and more',
//         page: const RightsScreen(),
//         ),
//       // Company is added in the next step
//     ];
//
//     return Scaffold(
//       appBar: const CustomAppBar(title: 'Manage'),
//       body: entries.isEmpty
//           ? const Center(child: Text('Nothing to manage yet'))
//           : ListView(
//         padding: const EdgeInsets.all(16),
//         children: entries
//             .map((e) => Card(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//           child: ListTile(
//             leading: Icon(e.icon),
//             title: Text(e.title),
//             subtitle: Text(e.subtitle),
//             trailing: const Icon(Icons.chevron_right),
//             onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.page)),
//           ),
//         ))
//             .toList(),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../core/widgets/page_header.dart';
import 'company_screen.dart';
import 'departments_screen.dart';
import 'rights_screen.dart';
import 'users_screen.dart';

/// Settings tab: only the entries the person has a right for.
class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionService.current!;

    final entries = <({IconData icon, String title, String subtitle, Widget page})>[
      if (s.has(Rights.departmentManage))
        (icon: Icons.account_tree_outlined, title: 'Departments', subtitle: 'Create, rename, switch off', page: const DepartmentsScreen()),
      if (s.hasAny(const [Rights.userCreate, Rights.userManage]))
        (icon: Icons.group_outlined, title: 'Users', subtitle: 'Add people, set departments and passwords', page: const UsersScreen()),
      if (s.has(Rights.rightsManage))
        (icon: Icons.tune, title: 'Rights', subtitle: 'Choose who can create forms and more', page: const RightsScreen()),
      if (s.has(Rights.companyManage) && !s.isIndividual)
        (icon: Icons.business_outlined, title: 'Company profile', subtitle: 'Details, registration and documents', page: const CompanyScreen()),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(title: 'Settings', subtitle: 'Manage your team and company'),
            Expanded(
              child: entries.isEmpty
                  ? Center(child: Text('Nothing to manage yet', style: GoogleFonts.poppins(color: Colors.grey.shade600)))
                  : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: entries
                    .map((e) => SoftCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.page)),
                  child: Row(
                    children: [
                      IconTile(e.icon),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: kInk)),
                            Text(e.subtitle, style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade700)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: kInk),
                    ],
                  ),
                ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}