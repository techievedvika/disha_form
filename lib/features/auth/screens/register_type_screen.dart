import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/auth_widgets.dart';
import 'register_personal_screen.dart';

/// Step 0: Individual or Organisational.
class RegisterTypeScreen extends StatelessWidget {
  const RegisterTypeScreen({super.key});

  void _open(BuildContext context, bool organisation) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterPersonalScreen(organisation: organisation)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'How will you use Disha?',
      child: Column(
        children: [
          _TypeCard(
            icon: Icons.person_rounded,
            title: 'Individual',
            description: 'I work on my own and have no organisation. I can still add a team later.',
            onTap: () => _open(context, false),
          ),
          const SizedBox(height: 12),
          _TypeCard(
            icon: Icons.apartment_rounded,
            title: 'Organisational',
            description: 'I have an organisation or foundation with people, departments and forms.',
            onTap: () => _open(context, true),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Already have an account? Log in', style: GoogleFonts.poppins(color: Colors.indigo.shade700)),
          ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _TypeCard({required this.icon, required this.title, required this.description, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.indigo.shade200),
          color: Colors.indigo.shade50,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.indigo.shade600, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(description, style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade700)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}