// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../../auth/login_screen.dart';
// import '../../data/models/user_session_model.dart';
// import '../../service/api_client.dart';
// import '../../service/auth_service.dart';
// import '../../service/session_service.dart';
// import '../widgets/normal_widgets/custom_appbar.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   UserSession s = SessionService.current!;
//   bool _busy = false;
//
//   static const Color primary = Color(0xFF263B63);
//   static const Color background = Color(0xFFF5F7FB);
//
//   Future<void> _refresh() async {
//     if (_busy) return;
//
//     setState(() => _busy = true);
//
//     try {
//       final fresh = await AuthService.refresh();
//
//       if (mounted) {
//         setState(() => s = fresh);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Profile updated successfully')),
//         );
//       }
//     } on ApiException catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.message)),
//         );
//       }
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Could not refresh profile')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   Future<void> _logout() async {
//     await AuthService.logout();
//
//     if (!mounted) return;
//
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (_) => LoginScreen()),
//           (route) => false,
//     );
//   }
//
//   Widget _sectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 4, bottom: 12, top: 22),
//       child: Text(
//         title,
//         style: GoogleFonts.poppins(
//           fontSize: 14,
//           fontWeight: FontWeight.w600,
//           color: primary,
//         ),
//       ),
//     );
//   }
//
//   Widget _infoCard({
//     required IconData icon,
//     required String title,
//     required String? value,
//   }) {
//     if (value!.trim().isEmpty) return const SizedBox.shrink();
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFE9EDF3)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Container(
//             height: 42,
//             width: 42,
//             decoration: BoxDecoration(
//               color: primary.withValues(alpha: 0.07),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: primary, size: 21),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: GoogleFonts.poppins(
//                     fontSize: 11,
//                     color: Colors.grey.shade500,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: 13,
//                     color: const Color(0xFF252D3B),
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _profileHeader() {
//     final name = s.name.trim();
//     final initial = name.isEmpty ? '?' : name[0].toUpperCase();
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(4),
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(
//               color:  primary.withValues(alpha: 0.5),
//               width: 2,
//             ),
//           ),
//           child: CircleAvatar(
//               radius: 37,
//               backgroundColor: primary,
//               // child: Text(
//               //   initial,
//               //   style: GoogleFonts.poppins(
//               //     fontSize: 30,
//               //     fontWeight: FontWeight.w600,
//               //     color: primary,
//               //   ),
//               // ),
//               child: Icon(
//                 Icons.person,
//                 color: Colors.white,
//                 size: 40,
//               )
//           ),
//         ),
//         const SizedBox(height: 10),
//         Text(
//           name.isEmpty ? 'User' : name,
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: GoogleFonts.poppins(
//             color: primary,
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 5),
//         // Text(
//         //   s.roleName,
//         //   maxLines: 1,
//         //   overflow: TextOverflow.ellipsis,
//         //   style: GoogleFonts.poppins(
//         //     color: Colors.white,
//         //     fontSize: 11,
//         //     fontWeight: FontWeight.w500,
//         //   ),
//         // ),
//         Container(
//           padding: const EdgeInsets.symmetric(
//             horizontal: 14,
//             vertical: 5,
//           ),
//           decoration: BoxDecoration(
//             color: primary.withValues(alpha: 0.14),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Text(
//             s.roleName,
//             style: GoogleFonts.poppins(
//               color: primary,
//               fontSize: 11,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _logoutButton() {
//     return InkWell(
//       onTap: _logout,
//       borderRadius: BorderRadius.circular(14),
//       child: Container(
//         padding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 16,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(color: const Color(0xFFFFE0E0)),
//         ),
//         child: Row(
//           children: [
//             const Icon(Icons.logout_rounded, color: Colors.red, size: 21),
//             const SizedBox(width: 13),
//             Expanded(
//               child: Text(
//                 'Log out',
//                 style: GoogleFonts.poppins(
//                   fontSize: 13,
//                   color: Colors.red.shade700,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//             Icon(
//               Icons.arrow_forward_ios_rounded,
//               size: 15,
//               color: Colors.red.shade300,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: background,
//       appBar: CustomAppBar(
//         title: 'My Profile',
//         actions: [
//           IconButton(
//             tooltip: 'Refresh profile',
//             onPressed: _busy ? null : _refresh,
//             icon: _busy
//                 ? const SizedBox(
//               height: 19,
//               width: 19,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Colors.white,
//               ),
//             )
//                 : const Icon(Icons.refresh_rounded, color: Colors.white),
//           ),
//           const SizedBox(width: 6),
//         ],
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refresh,
//         child: ListView(
//           padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
//           children: [
//             _profileHeader(),
//
//             _sectionTitle('PERSONAL INFORMATION'),
//
//             _infoCard(
//               icon: Icons.email_outlined,
//               title: 'Email Address',
//               value: s.email,
//             ),
//
//             _infoCard(
//               icon: Icons.phone_outlined,
//               title: 'Mobile Number',
//               value: s.mobileNumber,
//             ),
//
//             if(s.isIndividual == false)
//               _sectionTitle('ORGANIZATION DETAILS'),
//
//             _infoCard(
//               icon: Icons.business_outlined,
//               title: 'Company',
//               value: s.company?.name ?? '',
//             ),
//
//             _infoCard(
//               icon: Icons.account_tree_outlined,
//               title: 'Departments',
//               value: s.departments.map((d) => d.name).join(', '),
//             ),
//
//             _sectionTitle('ACCOUNT'),
//
//             _logoutButton(),
//
//             const SizedBox(height: 24),
//
//             Center(
//               child: Text(
//                 'Account Information',
//                 style: GoogleFonts.poppins(
//                   fontSize: 10,
//                   color: Colors.grey.shade400,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../core/widgets/page_header.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserSession s = SessionService.current!;
  bool _busy = false;

  static const Color primary = Color(0xFF263B63);
  static const Color background = Color(0xFFF5F7FB);

  Future<void> _refresh() async {
    setState(() => _busy = true);
    try {
      final fresh = await AuthService.refresh();
      if (mounted) setState(() => s = fresh);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not refresh')));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LoginScreen()), (r) => false);
  }

  Widget _row(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          IconTile(icon, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                Text(value, style: GoogleFonts.poppins(fontSize: 14.5, color: kInk, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileHeader() {
    final name = s.name.trim();
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color:  primary.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: CircleAvatar(
              radius: 37,
              backgroundColor: primary,
              // child: Text(
              //   initial,
              //   style: GoogleFonts.poppins(
              //     fontSize: 30,
              //     fontWeight: FontWeight.w600,
              //     color: primary,
              //   ),
              // ),
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 40,
              )
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name.isEmpty ? 'User' : name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: primary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        // Text(
        //   s.roleName,
        //   maxLines: 1,
        //   overflow: TextOverflow.ellipsis,
        //   style: GoogleFonts.poppins(
        //     color: Colors.white,
        //     fontSize: 11,
        //     fontWeight: FontWeight.w500,
        //   ),
        // ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            s.roleName,
            style: GoogleFonts.poppins(
              color: primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Profile',
              subtitle: 'Your account and access',
              trailing: IconButton(
                onPressed: _busy ? null : _refresh,
                tooltip: 'Refresh my access',
                icon: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded, color: kInk),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _profileHeader(),
                  SizedBox(height: 20),
                  // SoftCard(
                  //   padding: const EdgeInsets.all(18),
                  //   child: Row(
                  //     children: [
                  //       CircleAvatar(
                  //         radius: 30,
                  //         backgroundColor: kTile,
                  //         child: Text(
                  //           s.name.isEmpty ? '?' : s.name[0].toUpperCase(),
                  //           style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w600, color: kAccent),
                  //         ),
                  //       ),
                  //       const SizedBox(width: 16),
                  //       Expanded(
                  //         child: Column(
                  //           crossAxisAlignment: CrossAxisAlignment.start,
                  //           children: [
                  //             Text(s.name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: kInk)),
                  //             Container(
                  //               margin: const EdgeInsets.only(top: 4),
                  //               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  //               decoration: BoxDecoration(color: kTile, borderRadius: BorderRadius.circular(10)),
                  //               child: Text(s.roleName, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: kAccent)),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        _row(Icons.email_outlined, 'Email', s.email),
                        _row(Icons.phone_outlined, 'Mobile', s.mobileNumber),
                        _row(Icons.business_outlined, 'Company', s.company?.name),
                        _row(Icons.account_tree_outlined, 'Departments', s.departments.map((d) => d.name).join(', ')),
                      ],
                    ),
                  ),
                  SoftCard(
                    onTap: _logout,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.logout, color: Colors.red, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text('Log out', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}