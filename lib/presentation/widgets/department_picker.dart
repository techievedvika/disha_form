import 'package:flutter/material.dart';
import '../../service/department_service.dart';

/// Multi-select of departments. Returns the chosen ids, or null when cancelled.
Future<List<String>?> showDepartmentPicker(
    BuildContext context, {
      required List<DepartmentItem> all,
      required List<String> selected,
    }) {
  final chosen = {...selected};

  return showDialog<List<String>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Departments'),
        content: SizedBox(
          width: double.maxFinite,
          child: all.isEmpty
              ? const Text('No departments yet. Create one first.')
              : ListView(
            shrinkWrap: true,
            children: all
                .map((d) => CheckboxListTile(
              dense: true,
              value: chosen.contains(d.id),
              title: Text(d.name),
              onChanged: (on) => setState(() => on == true ? chosen.add(d.id) : chosen.remove(d.id)),
            ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, chosen.toList()), child: const Text('Done')),
        ],
      ),
    ),
  );
}