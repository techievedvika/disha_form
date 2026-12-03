import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'check_email_screen.dart';
import 'register_company_screen.dart';

/// Personal details. Individual: creates the account here.
/// Organisational: continues to the company details.
class RegisterPersonalScreen extends StatefulWidget {
  final bool organisation;

  const RegisterPersonalScreen({super.key, required this.organisation});

  @override
  State<RegisterPersonalScreen> createState() => _RegisterPersonalScreenState();
}

class _RegisterPersonalScreenState extends State<RegisterPersonalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Map<String, dynamic> _personal() => {
    'account_type': widget.organisation ? 'organisation' : 'individual',
    'name': _name.text.trim(),
    'email': _email.text.trim(),
    'mobile_number': _mobile.text.trim(),
    'password': _password.text,
  };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.organisation) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RegisterCompanyScreen(personal: _personal())),
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      await AuthService.register(_personal());
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => CheckEmailScreen(email: _email.text.trim())),
            (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Your details',
      subtitle: widget.organisation ? 'Step 1 of 2' : 'Almost there',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            ErrorBanner(_error),
            AuthField(
              controller: _name,
              label: 'Full name',
              icon: Icons.person_outline,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            AuthField(
              controller: _email,
              label: 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            AuthField(
              controller: _mobile,
              label: 'Mobile number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.mobile,
            ),
            AuthField(
              controller: _password,
              label: 'Password',
              icon: Icons.lock_outline,
              password: true,
              validator: Validators.password,
            ),
            AuthField(
              controller: _confirm,
              label: 'Confirm password',
              icon: Icons.lock_outline,
              password: true,
              textInputAction: TextInputAction.done,
              validator: (v) => v != _password.text ? 'Passwords do not match' : null,
            ),
            const SizedBox(height: 4),
            AuthButton(
              label: widget.organisation ? 'Next' : 'Create account',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}