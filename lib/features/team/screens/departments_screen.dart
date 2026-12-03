import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../services/department_service.dart';


/// Create, rename and switch off departments (needs department.manage).
class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  List<DepartmentItem> _items = [];
  bool _loading = true;
  String? _error;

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
      _items = await DepartmentService.list(includeInactive: true);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load departments.';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String m, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(backgroundColor: error ? Colors.red : null, content: Text(m)));
  }

  Future<void> _run(Future<void> Function() action, String okMessage) async {
    try {
      await action();
      _snack(okMessage);
      _load();
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Something went wrong. Try again.', error: true);
    }
  }

  Future<void> _edit({DepartmentItem? dept}) async {
    final c = TextEditingController(text: dept?.name ?? '');
    final key = GlobalKey<FormState>();

    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(dept == null ? 'New department' : 'Rename department'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: c,
            autofocus: true,
            maxLength: 150,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, c.text.trim());
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null) return;

    if (dept == null) {
      _run(() => DepartmentService.create(name), 'Department created');
    } else {
      _run(() => DepartmentService.rename(dept.id, name), 'Department renamed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Departments'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('New department'),
      ),
      body: _loading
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
          Center(child: Text('No departments yet', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
        ])
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          itemCount: _items.length,
          itemBuilder: (_, i) {
            final d = _items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                title: Text(
                  d.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: d.isActive ? null : Colors.grey,
                  ),
                ),
                subtitle: Text(
                  '${d.memberCount} people${d.isActive ? '' : '  • inactive'}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: PopupMenuButton<String>(
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'toggle', child: Text(d.isActive ? 'Deactivate' : 'Activate')),
                  ],
                  onSelected: (v) {
                    if (v == 'rename') _edit(dept: d);
                    if (v == 'toggle') {
                      _run(() => DepartmentService.setActive(d.id, !d.isActive),
                          d.isActive ? 'Department deactivated' : 'Department activated');
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}