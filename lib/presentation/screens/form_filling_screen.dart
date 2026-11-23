// // lib/presentation/screens/form_filling_screen.dart
//
// import 'dart:convert';
// import 'package:disha_form/presentation/widgets/normal_widgets/custom_appbar.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../service/dynamic_form_widget_factory.dart';
//
// class FormFillingScreen extends StatefulWidget {
//   final String? formName;
//   final String? formId;
//   final dynamic formFields;
//
//   const FormFillingScreen({this.formName, this.formId, this.formFields, super.key});
//
//   @override
//   State<FormFillingScreen> createState() => _FormFillingScreenState();
// }
//
// class _FormFillingScreenState extends State<FormFillingScreen> {
//   List<dynamic> _fields = [];
//   final Map<String, dynamic> _formValues = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _parseFormFields();
//
//   }
//
//   void _parseFormFields() {
//     if (widget.formFields != null) {
//       try {
//         _fields = (widget.formFields is String)
//             ? jsonDecode(widget.formFields)
//             : widget.formFields;
//
//         _formValues.clear(); // Clear existing to prevent duplicates on rebuild
//
//         for (var field in _fields) {
//           String id = field['id'].toString();
//           String label = field['label'] ?? '';
//
//           // 1. Define the default value based on type
//           dynamic defaultValue = ""; // Default for text, mobile, date, etc.
//
//           if (field['type'] == 'checkbox') {
//             defaultValue = <String>[];
//           } else if (field['type'] == 'switch') {
//             defaultValue = false;
//           } else if (field['type'] == 'matrix') {
//             defaultValue = <String, dynamic>{};
//           } else if (field['type'] == 'address') {
//             defaultValue = ""; // Or a Map if your address widget returns one
//           }
//
//           // 2. Assign the Map structure to _formValues
//           _formValues[id] = {
//             'label': label,
//             'value': defaultValue,
//           };
//         }
//
//         print("Initialized Form Values: $_formValues");
//       } catch (e) {
//         debugPrint("Error parsing form fields: $e");
//       }
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBar(title: '${widget.formName}'),
//       body: _fields.isEmpty
//           ? const Center(child: Text("No fields found."))
//           : ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: _fields.length,
//         itemBuilder: (context, index) {
//           final field = _fields[index];
//           final String id = field['id'];
//
//           return Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: DynamicFormWidgetFactory.build(
//               context: context,
//               field: field,
//               currentValue: _formValues[id]['value'],
//               onChanged: (newValue) {
//                 setState(() {
//                   _formValues[id]['value'] = newValue;
//                 });
//               },
//             ),
//           );
//         },
//       ),
//       bottomNavigationBar: SafeArea(
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           child: ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.indigo,
//               minimumSize: const Size(double.infinity, 50),
//             ),
//             onPressed: () {
//               print("FINAL FORM DATA: $_formValues");
//               // You can now send _formValues back to your API
//             },
//             child: Text("Submit Form", style: GoogleFonts.poppins(color: Colors.white)),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/form_widget_model.dart';
import '../../service/api_client.dart';
import '../../service/dynamic_form_widget_factory.dart';
import '../../service/form_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';

/// Loads a form from the server, lets the person fill it, validates and submits.
/// Pops with `true` after a successful (or already-done) submission.
class FormFillingScreen extends StatefulWidget {
  final String formId;
  final String? formName;
  const FormFillingScreen({super.key, required this.formId, this.formName});

  @override
  State<FormFillingScreen> createState() => _FormFillingScreenState();
}

class _FormFillingScreenState extends State<FormFillingScreen> {
  List<FormWidgetModel> _widgets = [];
  final Map<String, dynamic> _values = {};
  final Set<String> _missing = {};

  bool _loading = true;
  bool _submitting = false;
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
      final d = await FormService.get(widget.formId);
      if (!d.item.canFill) {
        _error = d.item.isDone ? 'You have already filled this form for this period.' : 'You cannot fill this form right now.';
      } else {
        _widgets = d.widgets;
        _values.clear();
        for (final w in _widgets) {
          _values[w.id] = switch (w.type) {
            'checkbox' => <String>[],
            'switch' => false,
            'matrix' => <String, dynamic>{},
            _ => '',
          };
        }
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not open the form.';
    }
    if (mounted) setState(() => _loading = false);
  }

  bool _isEmpty(dynamic v) {
    if (v == null) return true;
    if (v is String) return v.trim().isEmpty;
    if (v is Iterable) return v.isEmpty;
    if (v is Map) return v.isEmpty;
    return false;
  }

  Future<void> _submit() async {
    _missing.clear();
    for (final w in _widgets) {
      final required = w.meta['required'] == true;
      if (required && w.type != 'switch' && _isEmpty(_values[w.id])) _missing.add(w.id);
    }
    if (_missing.isNotEmpty) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text('Please fill the ${_missing.length} required field(s).')),
      );
      return;
    }

    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final answers = <String, dynamic>{};
      for (final w in _widgets) {
        var v = _values[w.id];
        if (v is File) {
          v = await FormService.uploadFile(widget.formId, v);
        } else if (v is DateTime) {
          v = v.toIso8601String().substring(0, 10);
        }
        answers[w.id] = v;
      }

      await FormService.submit(widget.formId, answers);
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Submitted. Thank you!')));
      if (mounted) Navigator.pop(context, true);
      return;
    } on ApiException catch (e) {
      if (e.statusCode == 409) {
        messenger.showSnackBar(const SnackBar(content: Text('You have already submitted this form for this period.')));
        if (mounted) Navigator.pop(context, true);
        return;
      }
      messenger.showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not submit. Try again.')));
    }
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.formName ?? 'Form'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_error!, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ]),
        ),
      )
          : _widgets.isEmpty
          ? const Center(child: Text('This form has no fields.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _widgets.length,
        itemBuilder: (context, i) {
          final w = _widgets[i];
          final bad = _missing.contains(w.id);
          return Container(
            margin: const EdgeInsets.all(8),
            decoration: bad
                ? BoxDecoration(border: Border.all(color: Colors.red), borderRadius: BorderRadius.circular(8))
                : null,
            child: DynamicFormWidgetFactory.build(
              context: context,
              field: w.toJson(),
              currentValue: _values[w.id],
              onChanged: (v) => setState(() {
                _values[w.id] = v;
                _missing.remove(w.id);
              }),
            ),
          );
        },
      ),
      bottomNavigationBar: (_loading || _error != null || _widgets.isEmpty)
          ? null
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, minimumSize: const Size(double.infinity, 50)),
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('Submit', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}