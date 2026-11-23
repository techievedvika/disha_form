import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/response_model.dart';
import '../../service/api_client.dart';
import '../../service/response_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import 'response_detail_screen.dart';

/// All responses of one form, with CSV export. Opened from the Forms list.
class ResponsesScreen extends StatefulWidget {
  final String formId;
  final String formName;
  final bool canEdit;

  const ResponsesScreen({super.key, required this.formId, required this.formName, required this.canEdit});

  @override
  State<ResponsesScreen> createState() => _ResponsesScreenState();
}

class _ResponsesScreenState extends State<ResponsesScreen> {
  final List<ResponseItem> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _exporting = false;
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
      final p = await ResponseService.forForm(widget.formId, widget.formName);
      _items
        ..clear()
        ..addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load responses.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _more() async {
    setState(() => _loadingMore = true);
    try {
      final p = await ResponseService.forForm(widget.formId, widget.formName, page: _page + 1);
      _items.addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } catch (_) {}
    if (mounted) setState(() => _loadingMore = false);
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      await ResponseService.exportCsv(widget.formId, widget.formName);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not export')));
      }
    }
    if (mounted) setState(() => _exporting = false);
  }

  Future<void> _open(ResponseItem r) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ResponseDetailScreen(response: r, canEdit: widget.canEdit)),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.formName,
        actions: [
          _exporting
              ? const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          )
              : IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            tooltip: 'Export CSV',
            onPressed: _items.isEmpty ? null : _export,
          ),
        ],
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
          Center(child: Text('No responses yet', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
        ])
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _items.length + (_hasMore ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == _items.length) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: _loadingMore
                      ? const CircularProgressIndicator()
                      : TextButton(onPressed: _more, child: const Text('Load more')),
                ),
              );
            }
            final r = _items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                title: Text(r.userName ?? '-', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  '${r.submittedAt ?? ''}${r.edited ? '  • edited' : ''}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(r),
              ),
            );
          },
        ),
      ),
    );
  }
}