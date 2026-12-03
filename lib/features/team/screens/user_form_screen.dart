import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../services/department_service.dart';
import '../services/user_service.dart';
import '../widgets/department_picker.dart';


/// Add a team member, or edit one (name, email, mobile, role). Pops `true` when saved.
class UserFormScreen extends StatefulWidget {
  final ManagedUser? user; // null = add
  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name ?? '');
  late final _email = TextEditingController(text: widget.user?.email ?? '');
  late final _mobile = TextEditingController(text: widget.user?.mobile ?? '');
  final _password = TextEditingController();

  late int _roleId = widget.user?.roleId ?? 4;
  List<DepartmentItem> _departments = [];
  List<String> _deptIds = [];
  bool _saving = false;
  bool _showPassword = false;

  UserSession get _s => SessionService.current!;
  bool get _editing => widget.user != null;

  /// Roles this person may hand out: Admin only with admin.create, Head not for a Head.
  List<({int id, String name})> get _roles => [
    if (_s.has(Rights.adminCreate) && _s.role != UserRole.head) (id: 2, name: 'Admin'),
    if (_s.role != UserRole.head) (id: 3, name: 'Head'),
    (id: 4, name: 'User'),
  ];

  bool get _needsDepartment => !_editing && _roleId != 2;

  @override
  void initState() {
    super.initState();
    if (!_roles.any((r) => r.id == _roleId)) _roleId = _roles.last.id;
    if (!_editing) _loadDepartments();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loadDepartments() async {
    try {
      final list = await DepartmentService.list();
      if (!mounted) return;
      setState(() {
        _departments = list;
        // a Head with a single department: select it automatically
        if (_s.role == UserRole.head && list.length == 1) _deptIds = [list.first.id];
      });
    } catch (_) {}
  }

  Future<void> _pickDepartments() async {
    final r = await showDepartmentPicker(context, all: _departments, selected: _deptIds);
    if (r != null) setState(() => _deptIds = r);
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);

    if (_needsDepartment && _deptIds.isEmpty) {
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Select at least one department.')));
      return;
    }

    setState(() => _saving = true);
    try {
      if (_editing) {
        await UserService.update(
          widget.user!.id,
          name: _name.text.trim(),
          email: _email.text.trim(),
          mobile: _mobile.text.trim(),
          roleId: (_s.role != UserRole.head && _roleId != widget.user!.roleId) ? _roleId : null,
        );
      } else {
        await UserService.create(
          name: _name.text.trim(),
          email: _email.text.trim(),
          mobile: _mobile.text.trim(),
          password: _password.text,
          roleId: _roleId,
          departmentIds: _roleId == 2 ? [] : _deptIds,
        );
      }
      messenger.showSnackBar(SnackBar(content: Text(_editing ? 'User updated' : 'User added')));
      if (mounted) Navigator.pop(context, true);
      return;
    } on ApiException catch (e) {
      final detail = e.errors?.values.expand((v) => v is List ? v : [v]).join('\n');
      messenger.showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(detail != null && detail.isNotEmpty ? detail : e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not save. Try again.')));
    }
    if (mounted) setState(() => _saving = false);
  }

  InputDecoration _dec(String label, IconData icon) =>
      InputDecoration(labelText: label, prefixIcon: Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  @override
  Widget build(BuildContext context) {
    final deptNames = _departments.where((d) => _deptIds.contains(d.id)).map((d) => d.name).join(', ');
    final canPickRole = _roles.length > 1 && !(_editing && widget.user!.roleId == 1);

    return Scaffold(
      appBar: CustomAppBar(title: _editing ? 'Edit user' : 'Add user'),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: _dec('Full name', Icons.person_outline),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: _dec('Email', Icons.email_outlined),
              validator: (v) => (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              decoration: _dec('Mobile number', Icons.phone_outlined),
              validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a mobile number' : null,
            ),
            if (!_editing) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                decoration: _dec('Password (min 8)', Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                ),
                validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
              ),
            ],
            if (canPickRole) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                value: _roles.any((r) => r.id == _roleId) ? _roleId : null,
                decoration: _dec('Role', Icons.badge_outlined),
                items: _roles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
                onChanged: (v) => setState(() => _roleId = v ?? _roleId),
              ),
            ],
            if (_needsDepartment) ...[
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDepartments,
                child: InputDecorator(
                  decoration: _dec('Departments', Icons.account_tree_outlined),
                  child: Text(deptNames.isEmpty ? 'Select' : deptNames),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50)),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_editing ? 'Save changes' : 'Add user'),
            ),
          ],
        ),
      ),
    );
  }
}