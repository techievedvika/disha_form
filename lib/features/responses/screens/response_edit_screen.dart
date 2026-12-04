import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/text_limits.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../forms/models/form_widget_model.dart';
import '../../forms/services/dynamic_form_widget_factory.dart';
import '../../forms/services/form_service.dart';
import '../models/response_model.dart';
import '../services/response_service.dart';

/// Edit the answers of a response (owner / response.edit). Pops `true` when saved.
class ResponseEditScreen extends StatefulWidget {
  final ResponseItem response;
  const ResponseEditScreen({super.key, required this.response});

  @override
  State<ResponseEditScreen> createState() => _ResponseEditScreenState();
}

class _ResponseEditScreenState extends State<ResponseEditScreen> {
  List<FormWidgetModel> _widgets = [];
  final Map<String, dynamic> _values = {};
  final Set<String> _missing = {};
  bool _loading = true;
  bool _saving = false;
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
      final d = await FormService.get(widget.response.formId);
      _widgets = d.widgets;
      _values.clear();
      for (final w in _widgets) {
        final old = widget.response.answers[w.id];
        _values[w.id] = old ??
            switch (w.type) {
              'checkbox' => <String>[],
              'switch' => false,
              'matrix' => <String, dynamic>{},
              _ => '',
            };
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

  Future<void> _save() async {
    _missing
      ..clear()
      ..addAll(_widgets.where((w) => w.meta['required'] == true && w.type != 'switch' && _isEmpty(_values[w.id])).map((w) => w.id));

    if (_missing.isNotEmpty) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text('Please fill the ${_missing.length} required field(s).')),
      );
      return;
    }

    for (final w in _widgets) {
      final p = lengthProblem(w.label, w.meta, _values[w.id], unit: lengthUnit(w.type));
      if (p != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(p)));
        return;
      }
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final answers = <String, dynamic>{};
      for (final w in _widgets) {
        var v = _values[w.id];
        if (v is File) {
          v = await FormService.uploadFile(
            widget.response.formId,
            v,
            widgetId: w.id,
          );
        } else if (w.type == 'file_picker' && v is List) {
          final uploadedPaths = <String>[];

          for (final attachment in v) {
            if (attachment is File) {
              final path = await FormService.uploadFile(
                widget.response.formId,
                attachment,
                widgetId: w.id,

              );

              uploadedPaths.add(path);
            } else if (attachment is String &&
                attachment.trim().isNotEmpty) {
              uploadedPaths.add(attachment);
            }
          }

          v = uploadedPaths;
        } else if (v is DateTime) {
          v = v.toIso8601String().substring(0, 10);
        }
        answers[w.id] = v;
      }

      await ResponseService.update(widget.response.id, answers);
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Response updated')));
      if (mounted) Navigator.pop(context, true);
      return;
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not save. Try again.')));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Edit response'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!),
          TextButton(onPressed: _load, child: const Text('Try again')),
        ]),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _widgets.length,
        itemBuilder: (context, i) {
          final w = _widgets[i];
          return Container(
            margin: const EdgeInsets.all(8),
            decoration: _missing.contains(w.id)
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
      bottomNavigationBar: (_loading || _error != null)
          ? null
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, minimumSize: const Size(double.infinity, 50)),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('Save changes', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}