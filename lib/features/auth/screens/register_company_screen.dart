import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'check_email_screen.dart';

/// Step 2 of an organisational registration. More details (PAN, registration,
/// bank ...) can be added later from the company profile.
class RegisterCompanyScreen extends StatefulWidget {
  /// the personal details from the previous screen
  final Map<String, dynamic> personal;

  const RegisterCompanyScreen({super.key, required this.personal});

  @override
  State<RegisterCompanyScreen> createState() => _RegisterCompanyScreenState();
}

class _RegisterCompanyScreenState extends State<RegisterCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final TextEditingController _email;
  late final TextEditingController _mobile;
  final _address1 = TextEditingController();
  final _address2 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _country = TextEditingController(text: 'India');
  final _pincode = TextEditingController();

  bool _loading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    // pre-fill with the person's own email and mobile; they can change them
    _email = TextEditingController(text: '${widget.personal['email'] ?? ''}');
    _mobile = TextEditingController(text: '${widget.personal['mobile_number'] ?? ''}');
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _mobile, _address1, _address2, _city, _state, _country, _pincode]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = '';
    });

    final company = <String, dynamic>{
      'company_name': _name.text.trim(),
      'email': _email.text.trim(),
      'mobile': _mobile.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      'country': _country.text.trim(),
      if (_pincode.text.trim().isNotEmpty) 'pincode': _pincode.text.trim(),
      if (_address1.text.trim().isNotEmpty) 'address1': _address1.text.trim(),
      if (_address2.text.trim().isNotEmpty) 'address2': _address2.text.trim(),
    };

    try {
      await AuthService.register({...widget.personal, 'company': company});
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => CheckEmailScreen(email: '${widget.personal['email']}')),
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
      title: 'Organisation details',
      subtitle: 'Step 2 of 2',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            ErrorBanner(_error),
            AuthField(
              controller: _name,
              label: 'Organisation name',
              icon: Icons.apartment_outlined,
              validator: (v) => Validators.required(v, 'Organisation name'),
            ),
            AuthField(
              controller: _email,
              label: 'Organisation email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            AuthField(
              controller: _mobile,
              label: 'Organisation mobile',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.mobile,
            ),
            AuthField(controller: _address1, label: 'Address line 1 (optional)', icon: Icons.home_outlined),
            AuthField(controller: _address2, label: 'Address line 2 (optional)', icon: Icons.home_outlined),
            AuthField(
              controller: _city,
              label: 'City',
              icon: Icons.location_city_outlined,
              validator: (v) => Validators.required(v, 'City'),
            ),
            AuthField(
              controller: _state,
              label: 'State',
              icon: Icons.map_outlined,
              validator: (v) => Validators.required(v, 'State'),
            ),
            AuthField(
              controller: _country,
              label: 'Country',
              icon: Icons.public,
              validator: (v) => Validators.required(v, 'Country'),
            ),
            AuthField(
              controller: _pincode,
              label: 'Pincode (optional)',
              icon: Icons.pin_drop_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: Validators.pincode,
            ),
            const SizedBox(height: 4),
            AuthButton(label: 'Create account', loading: _loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}