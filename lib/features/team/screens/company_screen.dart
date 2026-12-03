import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../core/widgets/file_viewer.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../services/company_service.dart';


enum _T { text, email, phone, number, date }

class _F {
  final String key;
  final String label;
  final _T type;
  final bool required;
  final bool sensitive; // only the Super Admin may change it
  const _F(this.key, this.label, {this.type = _T.text, this.required = false, this.sensitive = false});
}

class _Doc {
  final String key;
  final String label;
  final bool sensitive;
  const _Doc(this.key, this.label, {this.sensitive = false});
}

class _Section {
  final String title;
  final List<_F> fields;
  final List<_Doc> docs;
  const _Section(this.title, this.fields, [this.docs = const []]);
}

const _sections = <_Section>[
  _Section('Basic details', [
    _F('company_name', 'Company name', required: true),
    _F('email', 'Email', type: _T.email, required: true),
    _F('mobile', 'Mobile', type: _T.phone, required: true),
  ], [_Doc('logo', 'Logo')]),
  _Section('Address', [
    _F('address1', 'Address line 1'),
    _F('address2', 'Address line 2'),
    _F('city', 'City', required: true),
    _F('state', 'State', required: true),
    _F('country', 'Country', required: true),
    _F('pincode', 'Pincode', type: _T.number),
  ]),
  _Section('Registration', [
    _F('pan', 'PAN', sensitive: true),
    _F('com_reg_no', 'Registration number'),
    _F('com_reg_type', 'Registration type'),
    _F('com_reg_date', 'Registration date', type: _T.date),
    _F('com_reg_expiry_date', 'Registration expiry', type: _T.date),
  ], [_Doc('pan_file', 'PAN document', sensitive: true), _Doc('com_reg_file', 'Registration document')]),
  _Section('12A', [
    _F('twelve_a_num', '12A number'),
    _F('twelve_a_start_date', 'Start date', type: _T.date),
    _F('twelve_a_end_date', 'End date', type: _T.date),
  ], [_Doc('twelve_a_file', '12A document')]),
  _Section('80G', [
    _F('eighty_g_num', '80G number'),
    _F('eighty_g_start_date', 'Start date', type: _T.date),
    _F('eighty_g_end_date', 'End date', type: _T.date),
  ], [_Doc('eighty_g_file', '80G document')]),
  _Section('FCRA, CSR and GST', [
    _F('fcra_num', 'FCRA number'),
    _F('fcra_date', 'FCRA date', type: _T.date),
    _F('csr_num', 'CSR number'),
    _F('gstin_num', 'GSTIN'),
  ], [_Doc('fcra_file', 'FCRA document'), _Doc('csr_file', 'CSR document'), _Doc('gstin_file', 'GST document')]),
  _Section('Bank', [
    _F('holder_name', 'Account holder'),
    _F('bank_name', 'Bank name'),
    _F('branch_name', 'Branch'),
    _F('account_no', 'Account number', type: _T.number, sensitive: true),
    _F('ifsc_no', 'IFSC'),
  ]),
];

/// Manage > Company profile (needs company.manage; organisations only).
class CompanyScreen extends StatefulWidget {
  const CompanyScreen({super.key});

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  final Map<String, TextEditingController> _c = {};
  Map<String, dynamic> _data = {};
  bool _loading = true;
  bool _saving = false;
  String? _uploading;
  String? _error;

  bool get _isSuper => SessionService.current!.role == UserRole.superAdmin;

  @override
  void initState() {
    super.initState();
    for (final s in _sections) {
      for (final f in s.fields) {
        _c[f.key] = TextEditingController();
      }
    }
    _load();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(dynamic v) {
    final s = v == null ? '' : '$v';
    return s.length >= 10 && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s) ? s.substring(0, 10) : s;
  }

  void _fill(Map<String, dynamic> data) {
    _data = data;
    for (final s in _sections) {
      for (final f in s.fields) {
        _c[f.key]!.text = _text(data[f.key]);
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _fill(await CompanyService.get());
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load the company profile.';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String m, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(backgroundColor: error ? Colors.red : null, content: Text(m)));
  }

  bool _locked(_F f) => f.sensitive && !_isSuper;

  Future<void> _save() async {
    final changes = <String, dynamic>{};

    for (final s in _sections) {
      for (final f in s.fields) {
        if (_locked(f)) continue;
        final now = _c[f.key]!.text.trim();
        if (now == _text(_data[f.key])) continue;

        if (now.isEmpty && f.required) {
          _snack('${f.label} cannot be empty.', error: true);
          return;
        }
        changes[f.key] = now.isEmpty ? null : now;
      }
    }

    if (changes.isEmpty) {
      _snack('Nothing changed');
      return;
    }

    setState(() => _saving = true);
    try {
      final fresh = await CompanyService.update(changes);
      if (mounted) setState(() => _fill(fresh));
      _snack('Company profile saved');
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Could not save. Try again.', error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _pickDate(_F f) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(_c[f.key]!.text.trim());
    final d = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 30),
    );
    if (d != null) setState(() => _c[f.key]!.text = d.toIso8601String().substring(0, 10));
  }

  Future<void> _upload(_Doc d) async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf']);
    final path = r?.files.single.path;
    if (path == null) return;

    final file = File(path);
    if (await file.length() > 10 * 1024 * 1024) {
      _snack('File is larger than 10 MB.', error: true);
      return;
    }

    setState(() => _uploading = d.key);
    try {
      final url = await CompanyService.uploadFile(d.key, file);
      if (mounted) setState(() => _data = {..._data, d.key: url});
      _snack('${d.label} uploaded');
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Upload failed. Try again.', error: true);
    }
    if (mounted) setState(() => _uploading = null);
  }

  InputDecoration _dec(_F f) => InputDecoration(
    labelText: f.required ? '${f.label} *' : f.label,
    helperText: _locked(f) ? 'Only the Super Admin can change this' : null,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    suffixIcon: f.type == _T.date && !_locked(f) ? const Icon(Icons.event) : null,
  );

  Widget _field(_F f) {
    final locked = _locked(f);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _c[f.key],
        readOnly: locked || f.type == _T.date,
        enabled: !locked,
        onTap: f.type == _T.date && !locked ? () => _pickDate(f) : null,
        keyboardType: switch (f.type) {
          _T.email => TextInputType.emailAddress,
          _T.phone => TextInputType.phone,
          _T.number => TextInputType.number,
          _ => TextInputType.text,
        },
        inputFormatters: f.key == 'pincode' ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: _dec(f),
      ),
    );
  }

  Widget _doc(_Doc d) {
    if (d.sensitive && !_isSuper) return const SizedBox.shrink();

    final url = _data[d.key]?.toString();
    final has = url != null && url.isNotEmpty;
    final isImage = has && RegExp(r'\.(jpg|jpeg|png|webp)$', caseSensitive: false).hasMatch(url);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (isImage)
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(url, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)))
          else
            Icon(has ? Icons.insert_drive_file : Icons.upload_file_outlined, size: 32, color: has ? Colors.indigo : Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13.5)),
              Text(has ? 'Uploaded' : 'Not uploaded', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
            ]),
          ),
          if (has) TextButton(onPressed: () => openRemoteFile(context, url), child: const Text('View')),
          _uploading == d.key
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(onPressed: _uploading == null ? () => _upload(d) : null, child: Text(has ? 'Replace' : 'Upload')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Company profile',
        actions: [
          if (!_loading && _error == null)
            _saving
                ? const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            )
                : IconButton(icon: const Icon(Icons.save, color: Colors.white), tooltip: 'Save', onPressed: _save),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          TextButton(onPressed: _load, child: const Text('Try again')),
        ]),
      )
          : ListView(
        padding: const EdgeInsets.all(12),
        children: _sections
            .map((s) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ExpansionTile(
            initiallyExpanded: s.title == 'Basic details',
            title: Text(s.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: [...s.fields.map(_field), ...s.docs.map(_doc)],
          ),
        ))
            .toList(),
      ),
    );
  }
}