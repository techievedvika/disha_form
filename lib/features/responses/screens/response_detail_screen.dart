// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../data/models/response_model.dart';
// import '../../service/form_service.dart';
// import '../widgets/normal_widgets/custom_appbar.dart';
// import 'response_edit_screen.dart';
//
// /// View of one response, with the form's own labels. Pops `true` when it was edited.
// class ResponseDetailScreen extends StatefulWidget {
//   final ResponseItem response;
//   final bool canEdit;
//   const ResponseDetailScreen({super.key, required this.response, this.canEdit = false});
//
//   @override
//   State<ResponseDetailScreen> createState() => _ResponseDetailScreenState();
// }
//
// class _ResponseDetailScreenState extends State<ResponseDetailScreen> {
//   final Map<String, String> _labels = {};
//   bool _loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadLabels();
//   }
//
//   Future<void> _loadLabels() async {
//     try {
//       final d = await FormService.get(widget.response.formId);
//       for (final w in d.widgets) {
//         _labels[w.id] = w.label.isEmpty ? w.type : w.label;
//       }
//     } catch (_) {
//       // fall back to the raw ids below
//     }
//     if (mounted) setState(() => _loading = false);
//   }
//
//   Future<void> _edit() async {
//     final saved = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(builder: (_) => ResponseEditScreen(response: widget.response)),
//     );
//     if (saved == true && mounted) Navigator.pop(context, true);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final r = widget.response;
//
//     final ids = <String>[
//       ..._labels.keys.where(r.answers.containsKey),
//       ...r.answers.keys.where((k) => !_labels.containsKey(k)),
//     ];
//
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: r.formName,
//         actions: [
//           if (widget.canEdit)
//             IconButton(icon: const Icon(Icons.edit, color: Colors.white), tooltip: 'Edit response', onPressed: _loading ? null : _edit),
//         ],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           if (r.userName != null)
//             Text('${r.userName}  •  ${r.userEmail ?? ''}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
//           Text(
//             'Submitted ${r.submittedAt ?? ''}${r.edited ? '  (edited)' : ''}',
//             style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
//           ),
//           const Divider(height: 24),
//           ...ids.map((id) => Padding(
//             padding: const EdgeInsets.only(bottom: 14),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Text(_labels[id] ?? id, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
//               const SizedBox(height: 2),
//               Text(answerText(r.answers[id]), style: GoogleFonts.poppins(fontSize: 15)),
//             ]),
//           )),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/answer_view.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../forms/services/form_service.dart';
import '../models/response_model.dart';
import 'response_edit_screen.dart';

/// View of one response, with the form's own labels. Pops `true` when it was edited.
class ResponseDetailScreen extends StatefulWidget {
  final ResponseItem response;
  final bool canEdit;
  const ResponseDetailScreen({super.key, required this.response, this.canEdit = false});

  @override
  State<ResponseDetailScreen> createState() => _ResponseDetailScreenState();
}

class _ResponseDetailScreenState extends State<ResponseDetailScreen> {
  final Map<String, String> _labels = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLabels();
  }

  Future<void> _loadLabels() async {
    try {
      final d = await FormService.get(widget.response.formId);
      for (final w in d.widgets) {
        _labels[w.id] = w.label.isEmpty ? w.type : w.label;
      }
    } catch (_) {
      // fall back to the raw ids below
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ResponseEditScreen(response: widget.response)),
    );
    if (saved == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.response;

    final ids = <String>[
      ..._labels.keys.where(r.answers.containsKey),
      ...r.answers.keys.where((k) => !_labels.containsKey(k)),
    ];

    return Scaffold(
      appBar: CustomAppBar(
        title: r.formName,
        actions: [
          if (widget.canEdit)
            IconButton(icon: const Icon(Icons.edit, color: Colors.white), tooltip: 'Edit response', onPressed: _loading ? null : _edit),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (r.userName != null)
            Text('${r.userName}  •  ${r.userEmail ?? ''}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          Text(
            'Submitted ${r.submittedAt ?? ''}${r.edited ? '  (edited)' : ''}',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
          ),
          const Divider(height: 24),
          ...ids.map((id) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_labels[id] ?? id, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 2),
              AnswerView(value: r.answers[id]),
            ]),
          )),
        ],
      ),
    );
  }
}