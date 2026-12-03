// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../data/models/form_item_model.dart';
// import '../../data/models/form_visibility.dart';
// import '../../data/models/user_session_model.dart';
// import '../../service/api_client.dart';
// import '../../service/form_service.dart';
// import '../../service/session_service.dart';
// import '../widgets/normal_widgets/custom_appbar.dart';
// import '../widgets/visibility_picker.dart';
// import 'form_builder_screen.dart';
// import 'form_filling_screen.dart';
// import 'responses_screen.dart';
//
// /// Forms tab: every form the person can see, with Pending / Done / Draft badges.
// class MyFormsScreen extends StatefulWidget {
//   final String? userId; // kept so older callers still compile; the session is used instead
//   const MyFormsScreen({super.key, this.userId});
//
//   @override
//   State<MyFormsScreen> createState() => _MyFormsScreenState();
// }
//
// class _MyFormsScreenState extends State<MyFormsScreen> {
//   List<FormItem> _forms = [];
//   bool _loading = true;
//   String? _error;
//   String _search = '';
//
//   UserSession get _s => SessionService.current!;
//
//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }
//
//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final list = await FormService.list();
//       if (mounted) setState(() => _forms = list);
//     } on ApiException catch (e) {
//       if (mounted) setState(() => _error = e.message);
//     } catch (_) {
//       if (mounted) setState(() => _error = 'Could not load forms. Check your connection.');
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   void _snack(String m, {bool error = false}) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(backgroundColor: error ? Colors.red : null, content: Text(m)));
//   }
//
//   Future<void> _open(FormItem f) async {
//     if (f.canFill) {
//       final done = await Navigator.push<bool>(
//         context,
//         MaterialPageRoute(builder: (_) => FormFillingScreen(formId: f.id, formName: f.formName)),
//       );
//       if (done == true) _load();
//     } else if (f.isOwner || _s.has(Rights.formEdit)) {
//       _edit(f);
//     }
//   }
//
//   Future<void> _edit(FormItem f) async {
//     final changed = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(builder: (_) => FormBuilderScreen(formId: f.id)),
//     );
//     if (changed == true) _load();
//   }
//
//   Future<void> _create() async {
//     final changed = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(builder: (_) => const FormBuilderScreen()),
//     );
//     if (changed == true) _load();
//   }
//
//   Future<void> _share(FormItem f) async {
//     try {
//       final detail = await FormService.get(f.id);
//       final targets = await FormService.shareTargets();
//       if (!mounted) return;
//       final v = await showVisibilitySheet(
//         context,
//         targets: targets,
//         initial: detail.visibility ?? const FormVisibility(type: VisibilityType.all),
//       );
//       if (v == null) return;
//       await FormService.setVisibility(f.id, v);
//       _snack('Sharing updated');
//       _load();
//     } on ApiException catch (e) {
//       _snack(e.message, error: true);
//     } catch (_) {
//       _snack('Could not update sharing', error: true);
//     }
//   }
//
//   Future<void> _delete(FormItem f) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (c) => AlertDialog(
//         title: const Text('Delete form?'),
//         content: Text('"${f.formName}" will be deleted. This cannot be undone.'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
//           TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
//         ],
//       ),
//     );
//     if (ok != true) return;
//     try {
//       await FormService.delete(f.id);
//       _snack('Form deleted');
//       _load();
//     } on ApiException catch (e) {
//       _snack(e.statusCode == 409 ? 'This form already has responses, so it cannot be deleted.' : e.message,
//           error: true);
//     } catch (_) {
//       _snack('Could not delete the form', error: true);
//     }
//   }
//
//   bool _canEdit(FormItem f) => f.isOwner || _s.has(Rights.formEdit);
//   bool _canShare(FormItem f) => f.isOwner || _s.has(Rights.formShare);
//   bool _canDelete(FormItem f) => f.isOwner || _s.has(Rights.formDelete);
//   // bool _canViewResponses(FormItem f) => f.isOwner || _s.has(Rights.responseView);
//   // bool _canEditResponses(FormItem f) => f.isOwner || _s.has(Rights.responseEdit);
//   bool _canViewResponses(FormItem f) => f.canViewResponses;
//   bool _canEditResponses(FormItem f) => f.canEditResponses;
//
//   void _responses(FormItem f) => Navigator.push(
//     context,
//     MaterialPageRoute(
//       builder: (_) => ResponsesScreen(formId: f.id, formName: f.formName, canEdit: _canEditResponses(f)),
//     ),
//   );
//
//   @override
//   Widget build(BuildContext context) {
//     final q = _search.toLowerCase();
//     final shown = _forms.where((f) => q.isEmpty || f.formName.toLowerCase().contains(q)).toList();
//
//     return Scaffold(
//       appBar: const CustomAppBar(title: 'Forms'),
//       floatingActionButton: _s.has(Rights.formCreate)
//           ? FloatingActionButton.extended(
//         onPressed: _create,
//         icon: const Icon(Icons.add),
//         label: const Text('New form'),
//       )
//           : null,
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
//             child: TextField(
//               decoration: InputDecoration(
//                 hintText: 'Search forms',
//                 prefixIcon: const Icon(Icons.search),
//                 isDense: true,
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//               onChanged: (v) => setState(() => _search = v.trim()),
//             ),
//           ),
//           Expanded(child: _body(shown)),
//         ],
//       ),
//     );
//   }
//
//   Widget _body(List<FormItem> shown) {
//     if (_loading && _forms.isEmpty) return const Center(child: CircularProgressIndicator());
//
//     if (_error != null && _forms.isEmpty) {
//       return Center(
//         child: Column(mainAxisSize: MainAxisSize.min, children: [
//           Text(_error!, textAlign: TextAlign.center),
//           TextButton(onPressed: _load, child: const Text('Try again')),
//         ]),
//       );
//     }
//
//     return RefreshIndicator(
//       onRefresh: _load,
//       child: shown.isEmpty
//           ? ListView(children: [
//         const SizedBox(height: 120),
//         Center(child: Text('No forms yet', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
//       ])
//           : ListView.builder(
//         padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
//         itemCount: shown.length,
//         itemBuilder: (_, i) => _card(shown[i]),
//       ),
//     );
//   }
//
//   Widget _card(FormItem f) {
//     final badge = f.isDraft
//         ? _badge('Draft', Colors.grey)
//         : f.canFill
//         ? (f.isDone ? _badge('Done', Colors.green) : _badge('Pending', Colors.orange))
//         : null;
//
//     final menu = <PopupMenuEntry<String>>[
//       if (_canViewResponses(f)) const PopupMenuItem(value: 'responses', child: Text('Responses')),
//       if (_canEdit(f)) const PopupMenuItem(value: 'edit', child: Text('Edit')),
//       if (_canShare(f)) const PopupMenuItem(value: 'share', child: Text('Share')),
//       if (_canDelete(f)) const PopupMenuItem(value: 'delete', child: Text('Delete')),
//     ];
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 10),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//       child: ListTile(
//         onTap: () => _open(f),
//         contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
//         title: Text(f.formName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
//         subtitle: Padding(
//           padding: const EdgeInsets.only(top: 4),
//           child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
//             if (badge != null) badge,
//             Text(f.frequency.frequency.label, style: GoogleFonts.poppins(fontSize: 12)),
//             if (!f.isOwner && f.ownerName != null)
//               Text('by ${f.ownerName}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
//             if (f.responseCount != null)
//               Text('${f.responseCount} responses', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
//           ]),
//         ),
//         trailing: menu.isEmpty
//             ? null
//             : PopupMenuButton<String>(
//           itemBuilder: (_) => menu,
//           onSelected: (v) {
//             if (v == 'responses') _responses(f);
//             if (v == 'edit') _edit(f);
//             if (v == 'share') _share(f);
//             if (v == 'delete') _delete(f);
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _badge(String text, MaterialColor c) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//     decoration: BoxDecoration(color: c.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.shade300)),
//     child: Text(text, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: c.shade800)),
//   );
// }

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../responses/screens/responses_screen.dart';
import '../builder/form_visibility_picker.dart';
import '../models/form_item_model.dart';
import '../models/form_visibility.dart';
import '../services/form_service.dart';
import 'form_builder_screen.dart';
import 'form_filling_screen.dart';

/// Forms tab: every form the person can see, with Pending / Done / Draft badges.
class MyFormsScreen extends StatefulWidget {
  final String? userId; // kept so older callers still compile; the session is used instead
  const MyFormsScreen({super.key, this.userId});

  @override
  State<MyFormsScreen> createState() => _MyFormsScreenState();
}

class _MyFormsScreenState extends State<MyFormsScreen> {
  List<FormItem> _forms = [];
  bool _loading = true;
  String? _error;
  String _search = '';
  int _tab = 0; // 0 all, 1 pending, 2 completed

  UserSession get _s => SessionService.current!;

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
      final list = await FormService.list();
      if (mounted) setState(() => _forms = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load forms. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String m, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(backgroundColor: error ? Colors.red : null, content: Text(m)));
  }

  Future<void> _open(FormItem f) async {
    if (f.canFill) {
      final done = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => FormFillingScreen(formId: f.id, formName: f.formName)),
      );
      if (done == true) _load();
    } else if (f.isOwner || _s.has(Rights.formEdit)) {
      _edit(f);
    }
  }

  Future<void> _edit(FormItem f) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormBuilderScreen(formId: f.id)),
    );
    if (changed == true) _load();
  }

  Future<void> _create() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormBuilderScreen()),
    );
    if (changed == true) _load();
  }

  Future<void> _share(FormItem f) async {
    try {
      final detail = await FormService.get(f.id);
      final targets = await FormService.shareTargets();
      if (!mounted) return;
      final v = await showVisibilitySheet(
        context,
        targets: targets,
        initial: detail.visibility ?? const FormVisibility(type: VisibilityType.all),
      );
      if (v == null) return;
      await FormService.setVisibility(f.id, v);
      _snack('Sharing updated');
      _load();
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Could not update sharing', error: true);
    }
  }

  Future<void> _delete(FormItem f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete form?'),
        content: Text('"${f.formName}" will be deleted. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await FormService.delete(f.id);
      _snack('Form deleted');
      _load();
    } on ApiException catch (e) {
      _snack(e.statusCode == 409 ? 'This form already has responses, so it cannot be deleted.' : e.message,
          error: true);
    } catch (_) {
      _snack('Could not delete the form', error: true);
    }
  }

  bool _canEdit(FormItem f) => f.isOwner || _s.has(Rights.formEdit);
  bool _canShare(FormItem f) => f.isOwner || _s.has(Rights.formShare);
  bool _canDelete(FormItem f) => f.isOwner || _s.has(Rights.formDelete);
  // bool _canViewResponses(FormItem f) => f.isOwner || _s.has(Rights.responseView);
  // bool _canEditResponses(FormItem f) => f.isOwner || _s.has(Rights.responseEdit);
  bool _canViewResponses(FormItem f) => f.canViewResponses;
  bool _canEditResponses(FormItem f) => f.canEditResponses;

  void _responses(FormItem f) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ResponsesScreen(formId: f.id, formName: f.formName, canEdit: _canEditResponses(f)),
    ),
  );

  // ---------- list / tabs ----------

  bool _isPending(FormItem f) => !f.isDraft && f.canFill && !f.isDone;
  bool _isCompleted(FormItem f) => !f.isDraft && f.canFill && f.isDone;

  static const _accent = Color(0xFF3730A3);
  static const _ink = Color(0xFF14134A);

  @override
  Widget build(BuildContext context) {
    final q = _search.toLowerCase();
    final searched = _forms.where((f) => q.isEmpty || f.formName.toLowerCase().contains(q)).toList();

    final shown = switch (_tab) {
      1 => searched.where(_isPending).toList(),
      2 => searched.where(_isCompleted).toList(),
      _ => searched,
    };

    return Scaffold(
      floatingActionButton: _s.has(Rights.formCreate)
          ? FloatingActionButton.extended(
        onPressed: _create,
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Icon(Icons.add),
        label: Text('New Form', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Forms', style: GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.w700, color: _ink, height: 1.1)),
                        Text('Manage and track your forms', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _loading ? null : _load,
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh_rounded, color: _ink),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: _accent.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search forms...',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
                    prefixIcon: const Icon(Icons.search, color: _accent),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _tabChip(0, 'All', Icons.grid_view_rounded, _forms.length),
                  const SizedBox(width: 8),
                  _tabChip(1, 'Pending', Icons.schedule, _forms.where(_isPending).length),
                  const SizedBox(width: 8),
                  _tabChip(2, 'Completed', Icons.check_circle_outline, _forms.where(_isCompleted).length),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _body(shown)),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(int i, String label, IconData icon, int count) {
    final on = _tab == i;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => setState(() => _tab = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: on ? _accent : Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(24),
          boxShadow: on ? [BoxShadow(color: _accent.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: on ? Colors.white : _ink),
            const SizedBox(width: 6),
            Text(
              '$label ($count)',
              style: GoogleFonts.poppins(fontSize: 13.5, fontWeight: FontWeight.w600, color: on ? Colors.white : _ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(List<FormItem> shown) {
    if (_loading && _forms.isEmpty) return const Center(child: CircularProgressIndicator());

    if (_error != null && _forms.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          TextButton(onPressed: _load, child: const Text('Try again')),
        ]),
      );
    }

    final empty = switch (_tab) {
      1 => 'No pending forms',
      2 => 'No completed forms yet',
      _ => 'No forms yet',
    };

    return RefreshIndicator(
      onRefresh: _load,
      child: shown.isEmpty
          ? ListView(children: [
        const SizedBox(height: 120),
        Center(child: Text(empty, style: GoogleFonts.poppins(color: Colors.grey.shade600))),
      ])
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        itemCount: shown.length,
        itemBuilder: (_, i) => _card(shown[i]),
      ),
    );
  }

  static const _icons = [Icons.description, Icons.cloud_upload_outlined, Icons.assignment_turned_in_outlined, Icons.article_outlined];

  Widget _card(FormItem f) {
    final icon = _icons[(int.tryParse(f.id) ?? 0) % _icons.length];

    final badge = f.isDraft
        ? _badge('Draft', Colors.grey, Icons.edit_note)
        : f.canFill
        ? (f.isDone ? _badge('Completed', Colors.green, Icons.check_circle_outline) : _badge('Pending', Colors.orange, Icons.schedule))
        : null;

    final menu = <PopupMenuEntry<String>>[
      if (_canViewResponses(f)) const PopupMenuItem(value: 'responses', child: Text('Responses')),
      if (_canEdit(f)) const PopupMenuItem(value: 'edit', child: Text('Edit')),
      if (_canShare(f)) const PopupMenuItem(value: 'share', child: Text('Share')),
      if (_canDelete(f)) const PopupMenuItem(value: 'delete', child: Text('Delete')),
    ];

    Widget bar() => Container(width: 1, height: 14, color: Colors.grey.shade400);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: _accent.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _open(f),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: const Color(0xFFE8E6FA), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: _accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.formName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: _ink),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (badge != null) badge,
                        if (badge != null) bar(),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey.shade700),
                          const SizedBox(width: 4),
                          Text(f.frequency.frequency.label, style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade800)),
                        ]),
                        bar(),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.person_outline, size: 14, color: Colors.grey.shade700),
                          const SizedBox(width: 4),
                          Text(
                            f.isOwner ? 'by you' : 'by ${f.ownerName ?? '-'}',
                            style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade800),
                          ),
                        ]),
                        if (f.responseCount != null)
                          Text('${f.responseCount} responses', style: GoogleFonts.poppins(fontSize: 12.5, color: _accent, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
              if (menu.isNotEmpty)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.grey.shade700, size: 22),
                  itemBuilder: (_) => menu,
                  onSelected: (v) {
                    if (v == 'responses') _responses(f);
                    if (v == 'edit') _edit(f);
                    if (v == 'share') _share(f);
                    if (v == 'delete') _delete(f);
                  },
                )
              else
                const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.chevron_right, color: _ink)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, MaterialColor c, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: c.shade50, borderRadius: BorderRadius.circular(10)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: c.shade800),
      const SizedBox(width: 4),
      Text(text, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: c.shade800)),
    ]),
  );
}