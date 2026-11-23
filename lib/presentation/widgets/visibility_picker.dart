import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/form_visibility.dart';
import '../../service/form_service.dart';

/// Who a form is shared with: everyone / department-wise / person-wise.
/// The parent owns the value; every change is reported through [onChanged].
class VisibilityPicker extends StatefulWidget {
  final ShareTargets targets;
  final FormVisibility value;
  final ValueChanged<FormVisibility> onChanged;

  const VisibilityPicker({
    super.key,
    required this.targets,
    required this.value,
    required this.onChanged,
  });

  @override
  State<VisibilityPicker> createState() => _VisibilityPickerState();
}

class _VisibilityPickerState extends State<VisibilityPicker> {
  String _search = '';

  FormVisibility get _v => widget.value;

  void _emit({VisibilityType? type, List<String>? departments, List<String>? users}) {
    widget.onChanged(FormVisibility(
      type: type ?? _v.type,
      departmentIds: departments ?? _v.departmentIds,
      userIds: users ?? _v.userIds,
    ));
  }

  void _toggleDepartment(String id, bool on) {
    final list = List<String>.from(_v.departmentIds);
    on ? (list.contains(id) ? null : list.add(id)) : list.remove(id);
    _emit(departments: list);
  }

  void _toggleUser(String id, bool on) {
    final list = List<String>.from(_v.userIds);
    on ? (list.contains(id) ? null : list.add(id)) : list.remove(id);
    _emit(users: list);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<VisibilityType>(
          value: _v.type,
          decoration: InputDecoration(
            labelText: 'Share this form with',
            prefixIcon: const Icon(Icons.share_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: VisibilityType.values
              .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
              .toList(),
          onChanged: (t) {
            if (t != null) _emit(type: t);
          },
        ),
        const SizedBox(height: 10),
        if (_v.type == VisibilityType.all)
          Text(
            'Everyone in your team can see and fill this form.',
            style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade700),
          ),
        if (_v.type == VisibilityType.department) _departments(),
        if (_v.type == VisibilityType.person) _people(),
      ],
    );
  }

  Widget _departments() {
    final list = widget.targets.departments;
    if (list.isEmpty) {
      return Text('No departments yet. Create one first.', style: GoogleFonts.poppins(fontSize: 12.5));
    }

    return Column(
      children: list.map((d) {
        return CheckboxListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _v.departmentIds.contains(d.id),
          title: Text(d.name, style: GoogleFonts.poppins(fontSize: 14)),
          subtitle: Text('${d.users.length} people', style: GoogleFonts.poppins(fontSize: 11.5)),
          onChanged: (on) => _toggleDepartment(d.id, on ?? false),
        );
      }).toList(),
    );
  }

  bool _matches(ShareUser u) {
    if (_search.isEmpty) return true;
    final q = _search.toLowerCase();
    return u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q);
  }

  Widget _people() {
    final groups = <MapEntry<String, List<ShareUser>>>[
      ...widget.targets.departments.map((d) => MapEntry(d.name, d.users)),
      if (widget.targets.noDepartment.isNotEmpty)
        MapEntry('No department', widget.targets.noDepartment),
    ];

    if (groups.every((g) => g.value.isEmpty)) {
      return Text('There is nobody else in your team yet.', style: GoogleFonts.poppins(fontSize: 12.5));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: 'Search people',
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (v) => setState(() => _search = v.trim()),
        ),
        const SizedBox(height: 6),
        Text(
          '${_v.userIds.length} selected',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.indigo.shade700),
        ),
        ...groups.map((g) {
          final users = g.value.where(_matches).toList();
          if (users.isEmpty) return const SizedBox.shrink();

          final selected = users.where((u) => _v.userIds.contains(u.id)).length;

          return ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: _search.isNotEmpty || selected > 0,
            title: Text(
              '${g.key}${selected > 0 ? '  ($selected)' : ''}',
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            children: users.map((u) {
              return CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _v.userIds.contains(u.id),
                title: Text(u.name, style: GoogleFonts.poppins(fontSize: 13.5)),
                subtitle: Text('${u.role} • ${u.email}', style: GoogleFonts.poppins(fontSize: 11.5)),
                onChanged: (on) => _toggleUser(u.id, on ?? false),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

/// null when the selection is not enough (nothing chosen) -> message to show
String? visibilityProblem(FormVisibility v) {
  if (v.type == VisibilityType.department && v.departmentIds.isEmpty) {
    return 'Select at least one department.';
  }
  if (v.type == VisibilityType.person && v.userIds.isEmpty) {
    return 'Select at least one person.';
  }
  return null;
}

/// Small sheet to change the sharing of an existing form. Returns the new value, or null.
Future<FormVisibility?> showVisibilitySheet(
    BuildContext context, {
      required ShareTargets targets,
      required FormVisibility initial,
    }) {
  return showModalBottomSheet<FormVisibility>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _VisibilitySheet(targets: targets, initial: initial),
  );
}

class _VisibilitySheet extends StatefulWidget {
  final ShareTargets targets;
  final FormVisibility initial;

  const _VisibilitySheet({required this.targets, required this.initial});

  @override
  State<_VisibilitySheet> createState() => _VisibilitySheetState();
}

class _VisibilitySheetState extends State<_VisibilitySheet> {
  late FormVisibility _value = widget.initial;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share form', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: VisibilityPicker(
                targets: widget.targets,
                value: _value,
                onChanged: (v) => setState(() {
                  _value = v;
                  _error = null;
                }),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: GoogleFonts.poppins(color: Colors.red.shade600, fontSize: 12.5)),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final problem = visibilityProblem(_value);
                    if (problem != null) {
                      setState(() => _error = problem);
                      return;
                    }
                    Navigator.pop(context, _value);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}