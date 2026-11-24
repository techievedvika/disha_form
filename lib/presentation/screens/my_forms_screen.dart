// import 'package:disha_form/presentation/widgets/normal_widgets/custom_appbar.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../auth/login_screen.dart';
// import '../../service/auth_service.dart';
// import '../../service/api_service.dart';
// import 'form_builder_screen.dart';
// import 'form_filling_screen.dart';
// import '../../core/utils/form_frequency.dart';
// import '../../data/models/user_session_model.dart';
// import '../../service/session_service.dart';
//
// class MyFormsScreen extends StatefulWidget {
//
//   final String userId;
//
//   const MyFormsScreen({super.key, required this.userId});
//   @override
//   State<MyFormsScreen> createState() => _MyFormsScreenState();
// }
//
// class _MyFormsScreenState extends State<MyFormsScreen> {
//
//   List<dynamic> _data = [];
//   bool _isLoading = false;
//   UserSession? _session;
//
//   @override
//   void initState() {
//     super.initState();
//     loadAllForms();
//     _fetchData();
//   }
//
//   Future<void> loadAllForms() async {
//     final allForms = await ApiService.getAllForms(widget.userId);
//
//     if (allForms != null) {
//       print("Total forms fetched: ${allForms.length}");
//
//       for (var form in allForms) {
//         print("Form Name: ${form["form_name"]}");
//         print("Fields: ${form["form"]}");
//       }
//     }
//   }
//
//
//   Future<void> _fetchData() async {
//     setState(() {
//       _isLoading = true;
//     });
//     try {
//       //final fetchedData = await ApiService.fetchData();
//       // final allForms = await ApiService.getAllForms(widget.userId);
//       // setState(() {
//       //   //_data = fetchedData;
//       //   _data = allForms ?? [];
//       // });
//       _session ??= await SessionService.load();
//       final allForms = await ApiService.getAllForms(widget.userId);
//       setState(() {
//         _data = (allForms ?? []).where(_visible).toList();
//       });
//     } catch (e) {
//       print('Error fetching data: $e');
//       setState(() => _data = []);
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   bool _visible(dynamic f) {
//     final s = _session;
//     if (s == null || s.role == UserRole.main) return true;
//     final raw = f['department_ids'];
//     if (raw is! List) return true; // backend not updated yet
//     return s.canSeeForm(raw.map((e) => e.toString()));
//   }
//
//   bool _isDone(dynamic f) => f['is_done'] == true || f['is_done'] == 1;
//
//   String _freqLabel(dynamic f) {
//     final fr = f['frequency'];
//     return FrequencyRule.fromJson(fr is Map ? Map<String, dynamic>.from(fr) : null)
//         .frequency
//         .label;
//   }
//
//   Future<void> _refreshData() async {
//     await _fetchData();
//   }
//
//   Widget _buildFormItem(dynamic form) {
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.indigo.shade400, Colors.indigo.shade600],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.indigo.withOpacity(0.3),
//             blurRadius: 12,
//             offset: Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => FormFillingScreen(
//                   formId: form['id'].toString(),
//                   formName: form['form_name'],
//                   formFields: form['form'],
//                 ),
//               ),
//             );
//           },
//           child: Padding(
//             padding: EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 // Icon container with pulse animation
//                 Container(
//                   width: 60,
//                   height: 60,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(15),
//                     border: Border.all(
//                       color: Colors.white.withOpacity(0.3),
//                       width: 2,
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.description_rounded,
//                     color: Colors.white,
//                     size: 32,
//                   ),
//                 ),
//                 SizedBox(width: 16),
//                 // Title and subtitle
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         form['form_name'] ?? 'No Name',
//                         style: GoogleFonts.poppins(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                           fontSize: 18,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         'Tap to fill form',
//                         style: GoogleFonts.poppins(
//                           color: Colors.white.withOpacity(0.8),
//                           fontWeight: FontWeight.w400,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Arrow icon with subtle background
//                 Container(
//                   padding: EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(
//                     Icons.arrow_forward_ios_rounded,
//                     color: Colors.white,
//                     size: 18,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: CustomAppBar(
//         title: "All Form",
//         centerTitle: false,
//         actions: [
//           IconButton(
//               icon: const Icon(Icons.edit_note_rounded, color: Colors.white),
//               tooltip: 'Create new form',
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => FormBuilderScreen(),
//                   ),
//                 );
//               }
//           ),
//           IconButton(
//             icon: const Icon(Icons.logout, color: Colors.white),
//             tooltip: 'Log out',
//             onPressed: () async {
//               await AuthService.logout();
//               if (!context.mounted) return;
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (_) => LoginScreen()),
//                     (route) => false,
//               );
//             },
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.small(
//         child: Icon(Icons.refresh),
//         onPressed: _refreshData,
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator(color: Colors.indigo))
//           : SafeArea(
//         child: RefreshIndicator(
//           onRefresh: _refreshData,
//           color: Colors.indigo,
//           child: _data.isEmpty
//               ? ListView(
//             children: [
//               SizedBox(height: MediaQuery.of(context).size.height * 0.3),
//               Center(
//                 child: Text(
//                   "No forms found",
//                   style: GoogleFonts.poppins(
//                     fontSize: 18,
//                     color: Colors.grey,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           )
//               : ListView.builder(
//             padding: const EdgeInsets.only(top: 8),
//             itemCount: _data.length,
//             itemBuilder: (context, index) {
//               final form = _data[index];
//               return _buildFormItem(form);
//             },
//           ),
//         ),
//       ),
//     );
//   }
//
// }
//

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/form_item_model.dart';
import '../../data/models/form_visibility.dart';
import '../../data/models/user_session_model.dart';
import '../../service/api_client.dart';
import '../../service/form_service.dart';
import '../../service/session_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import '../widgets/visibility_picker.dart';
import 'form_builder_screen.dart';
import 'form_filling_screen.dart';
import 'responses_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final q = _search.toLowerCase();
    final shown = _forms.where((f) => q.isEmpty || f.formName.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Forms'),
      floatingActionButton: _s.has(Rights.formCreate)
          ? FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('New form'),
      )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search forms',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          Expanded(child: _body(shown)),
        ],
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

    return RefreshIndicator(
      onRefresh: _load,
      child: shown.isEmpty
          ? ListView(children: [
        const SizedBox(height: 120),
        Center(child: Text('No forms yet', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
      ])
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        itemCount: shown.length,
        itemBuilder: (_, i) => _card(shown[i]),
      ),
    );
  }

  Widget _card(FormItem f) {
    final badge = f.isDraft
        ? _badge('Draft', Colors.grey)
        : f.canFill
        ? (f.isDone ? _badge('Done', Colors.green) : _badge('Pending', Colors.orange))
        : null;

    final menu = <PopupMenuEntry<String>>[
      if (_canViewResponses(f)) const PopupMenuItem(value: 'responses', child: Text('Responses')),
      if (_canEdit(f)) const PopupMenuItem(value: 'edit', child: Text('Edit')),
      if (_canShare(f)) const PopupMenuItem(value: 'share', child: Text('Share')),
      if (_canDelete(f)) const PopupMenuItem(value: 'delete', child: Text('Delete')),
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: () => _open(f),
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        title: Text(f.formName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (badge != null) badge,
            Text(f.frequency.frequency.label, style: GoogleFonts.poppins(fontSize: 12)),
            if (!f.isOwner && f.ownerName != null)
              Text('by ${f.ownerName}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
            if (f.responseCount != null)
              Text('${f.responseCount} responses', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
          ]),
        ),
        trailing: menu.isEmpty
            ? null
            : PopupMenuButton<String>(
          itemBuilder: (_) => menu,
          onSelected: (v) {
            if (v == 'edit') _edit(f);
            if (v == 'share') _share(f);
            if (v == 'delete') _delete(f);
          },
        ),
      ),
    );
  }

  Widget _badge(String text, MaterialColor c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: c.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.shade300)),
    child: Text(text, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: c.shade800)),
  );
}