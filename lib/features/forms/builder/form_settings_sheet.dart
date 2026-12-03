import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/form_frequency.dart';
import '../models/form_visibility.dart';
import '../services/form_service.dart';
import 'form_visibility_picker.dart';


/// What the person chooses when saving a form.
class FormSettings {
  final String name;
  final bool publish; // false = draft
  final FrequencyRule frequency;

  /// null = the person may not change the sharing (the section is hidden)
  final FormVisibility? visibility;

  const FormSettings({
    required this.name,
    required this.publish,
    required this.frequency,
    required this.visibility,
  });
}

/// Opens the "Form settings" sheet. Returns the settings when the person taps Save.
Future<FormSettings?> showFormSettingsSheet(
    BuildContext context, {
      required FormSettings initial,
      required bool editing,
    }) {
  return showModalBottomSheet<FormSettings>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.92,
      child: _FormSettingsSheet(initial: initial, editing: editing),
    ),
  );
}

class _FormSettingsSheet extends StatefulWidget {
  final FormSettings initial;
  final bool editing;

  const _FormSettingsSheet({required this.initial, required this.editing});

  @override
  State<_FormSettingsSheet> createState() => _FormSettingsSheetState();
}

class _FormSettingsSheetState extends State<_FormSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.initial.name);
  late final TextEditingController _interval =
  TextEditingController(text: '${widget.initial.frequency.intervalDays}');

  late bool _publish = widget.initial.publish;
  late FormFrequency _frequency = widget.initial.frequency.frequency;
  late DateTime? _startDate = widget.initial.frequency.startDate;
  late FormVisibility? _visibility = widget.initial.visibility;

  ShareTargets? _targets;
  String? _targetsError;
  String? _visibilityError;

  bool get _hasVisibility => widget.initial.visibility != null;

  @override
  void initState() {
    super.initState();
    if (_hasVisibility) _loadTargets();
  }

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  Future<void> _loadTargets() async {
    setState(() => _targetsError = null);
    try {
      final t = await FormService.shareTargets();
      if (mounted) setState(() => _targets = t);
    } on ApiException catch (e) {
      if (mounted) setState(() => _targetsError = e.message);
    } catch (_) {
      if (mounted) setState(() => _targetsError = 'Could not load people and departments.');
    }
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_visibility != null) {
      final problem = visibilityProblem(_visibility!);
      if (problem != null) {
        setState(() => _visibilityError = problem);
        return;
      }
    }

    Navigator.pop(
      context,
      FormSettings(
        name: _name.text.trim(),
        publish: _publish,
        frequency: FrequencyRule(
          frequency: _frequency,
          intervalDays: _frequency == FormFrequency.custom ? int.parse(_interval.text.trim()) : 1,
          startDate: _frequency == FormFrequency.custom ? _startDate : null,
        ),
        visibility: _visibility,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.editing ? 'Update form' : 'Save form',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _name,
                      maxLength: 100,
                      decoration: InputDecoration(
                        labelText: 'Form name',
                        prefixIcon: const Icon(Icons.description_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a form name' : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _publish,
                      title: Text(_publish ? 'Published' : 'Draft', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        _publish
                            ? 'People it is shared with can fill it.'
                            : 'Only you and admins can see it. Nobody can fill it yet.',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      onChanged: (v) => setState(() => _publish = v),
                    ),
                    const Divider(),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<FormFrequency>(
                      value: _frequency,
                      decoration: InputDecoration(
                        labelText: 'How often must it be filled?',
                        prefixIcon: const Icon(Icons.repeat),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: FormFrequency.values
                          .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                          .toList(),
                      onChanged: (f) => setState(() => _frequency = f ?? _frequency),
                    ),
                    if (_frequency == FormFrequency.custom) ...[
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _interval,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: 'Every (days)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                return (n == null || n < 1 || n > 365) ? '1 to 365' : null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                              icon: const Icon(Icons.event),
                              label: Text(
                                _startDate == null
                                    ? 'Start: today'
                                    : 'Start: ${_startDate!.toIso8601String().substring(0, 10)}',
                              ),
                              onPressed: _pickStartDate,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      _frequency == FormFrequency.once
                          ? 'Each person can fill it one time.'
                          : 'Each person can fill it once in every period.',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    if (_hasVisibility) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 6),
                      _visibilitySection(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: (_hasVisibility && _targets == null && _targetsError == null) ? null : _save,
                  child: Text(widget.editing ? 'Update' : 'Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _visibilitySection() {
    if (_targetsError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_targetsError!, style: GoogleFonts.poppins(color: Colors.red.shade600, fontSize: 12.5)),
          TextButton(onPressed: _loadTargets, child: const Text('Try again')),
        ],
      );
    }

    if (_targets == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VisibilityPicker(
          targets: _targets!,
          value: _visibility!,
          onChanged: (v) => setState(() {
            _visibility = v;
            _visibilityError = null;
          }),
        ),
        if (_visibilityError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_visibilityError!, style: GoogleFonts.poppins(color: Colors.red.shade600, fontSize: 12.5)),
          ),
      ],
    );
  }
}