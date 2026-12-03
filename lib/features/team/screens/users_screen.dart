import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../services/department_service.dart';
import '../services/user_service.dart';
import '../widgets/department_picker.dart';
import 'user_form_screen.dart';

/// Manage > Users: list, add, edit, departments, reset password, deactivate.
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final List<ManagedUser> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String _q = '';

  UserSession get _s => SessionService.current!;
  bool get _canCreate => _s.has(Rights.userCreate);
  bool get _canManage => _s.has(Rights.userManage);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await UserService.list(q: _q);
      _items
        ..clear()
        ..addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load users.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _more() async {
    setState(() => _loadingMore = true);
    try {
      final p = await UserService.list(q: _q, page: _page + 1);
      _items.addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } catch (_) {}
    if (mounted) setState(() => _loadingMore = false);
  }

  void _snack(String m, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(backgroundColor: error ? Colors.red : null, content: Text(m)));
  }

  Future<void> _run(Future<void> Function() action, String ok) async {
    try {
      await action();
      _snack(ok);
      _load();
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Something went wrong. Try again.', error: true);
    }
  }

  Future<void> _openForm([ManagedUser? u]) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => UserFormScreen(user: u)));
    if (saved == true) _load();
  }

  Future<void> _departments(ManagedUser u) async {
    try {
      final all = await DepartmentService.list();
      if (!mounted) return;
      final picked = await showDepartmentPicker(context, all: all, selected: u.departments.map((d) => d.id).toList());
      if (picked == null) return;
      if (picked.isEmpty && u.roleId != 2) {
        _snack('Select at least one department.', error: true);
        return;
      }
      _run(() => UserService.setDepartments(u.id, picked), 'Departments updated');
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Could not load departments.', error: true);
    }
  }

  Future<void> _password(ManagedUser u) async {
    final c = TextEditingController();
    final key = GlobalKey<FormState>();
    final pw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New password for ${u.name}'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: c,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Password (min 8)'),
            validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, c.text);
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (pw != null) _run(() => UserService.setPassword(u.id, pw), 'Password changed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Users'),
      floatingActionButton: _canCreate
          ? FloatingActionButton.extended(onPressed: () => _openForm(), icon: const Icon(Icons.person_add_alt), label: const Text('Add user'))
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search name or email',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (v) {
                _q = v.trim();
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_error!),
                TextButton(onPressed: _load, child: const Text('Try again')),
              ]),
            )
                : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(children: [
                const SizedBox(height: 120),
                Center(child: Text('No users found', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
              ])
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                itemCount: _items.length + (_hasMore ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == _items.length) {
                    return Center(
                      child: _loadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: _more, child: const Text('Load more')),
                    );
                  }
                  return _tile(_items[i]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(ManagedUser u) {
    final depts = u.departments.map((d) => d.name).join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        title: Text(
          u.name,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: u.isActive ? null : Colors.grey),
        ),
        subtitle: Text(
          '${u.roleName}${u.isActive ? '' : '  • inactive'}\n${u.email}${depts.isEmpty ? '' : '\n$depts'}',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: _canManage
            ? PopupMenuButton<String>(
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'depts', child: Text('Departments')),
            const PopupMenuItem(value: 'password', child: Text('Reset password')),
            PopupMenuItem(value: 'active', child: Text(u.isActive ? 'Deactivate' : 'Activate')),
          ],
          onSelected: (v) {
            if (v == 'edit') _openForm(u);
            if (v == 'depts') _departments(u);
            if (v == 'password') _password(u);
            if (v == 'active') {
              _run(() => UserService.setActive(u.id, !u.isActive), u.isActive ? 'User deactivated' : 'User activated');
            }
          },
        )
            : null,
      ),
    );
  }
}