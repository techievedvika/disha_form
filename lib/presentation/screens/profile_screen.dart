import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/login_screen.dart';
import '../../data/models/user_session_model.dart';
import '../../service/api_client.dart';
import '../../service/auth_service.dart';
import '../../service/session_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserSession s = SessionService.current!;
  bool _busy = false;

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

  Widget _row(IconData icon, String label, String? value) => (value == null || value.isEmpty)
      ? const SizedBox.shrink()
      : ListTile(
    leading: Icon(icon),
    title: Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
    subtitle: Text(value, style: GoogleFonts.poppins(fontSize: 15)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh my access',
            onPressed: _busy ? null : _refresh,
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 36,
              child: Text(s.name.isEmpty ? '?' : s.name[0].toUpperCase(), style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 10),
          Center(child: Text(s.name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600))),
          Center(child: Text(s.roleName, style: GoogleFonts.poppins(color: Colors.indigo))),
          const SizedBox(height: 8),
          _row(Icons.email_outlined, 'Email', s.email),
          _row(Icons.phone_outlined, 'Mobile', s.mobileNumber),
          _row(Icons.business_outlined, 'Company', s.company?.name),
          _row(Icons.account_tree_outlined, 'Departments', s.departments.map((d) => d.name).join(', ')),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Log out'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}