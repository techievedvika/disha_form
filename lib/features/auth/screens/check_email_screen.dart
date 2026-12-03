import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'login_screen.dart';

/// Shown after registering (and when a login is blocked because the email is not verified).
class CheckEmailScreen extends StatefulWidget {
  final String email;

  const CheckEmailScreen({super.key, required this.email});

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen> {
  bool _sending = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    String message;
    try {
      message = await AuthService.resendVerification(widget.email);
    } on ApiException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Check your email',
      showBack: false,
      child: Column(
        children: [
          Icon(Icons.mark_email_read_outlined, size: 64, color: Colors.indigo.shade600),
          const SizedBox(height: 12),
          Text(
            'We sent a verification link to',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 4),
          Text(
            widget.email,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Open the link, then come back and log in. The link works for 24 hours.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 20),
          AuthButton(
            label: 'Go to log in',
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => LoginScreen()),
                  (route) => false,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _sending ? null : _resend,
            child: Text(
              _sending ? 'Sending...' : 'Resend email',
              style: GoogleFonts.poppins(color: Colors.indigo.shade700),
            ),
          ),
        ],
      ),
    );
  }
}