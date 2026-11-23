import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/response_model.dart';
import '../../service/api_client.dart';
import '../../service/response_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import 'response_detail_screen.dart';

/// "My submissions" tab: what the person has filled in the past (read only).
class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key});

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  final List<ResponseItem> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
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
      final p = await ResponseService.mine();
      _items
        ..clear()
        ..addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load your submissions.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _more() async {
    setState(() => _loadingMore = true);
    try {
      final p = await ResponseService.mine(page: _page + 1);
      _items.addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } catch (_) {}
    if (mounted) setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'My submissions'),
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
          Center(child: Text('Nothing submitted yet', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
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
                title: Text(r.formName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  '${r.submittedAt ?? ''}${r.edited ? '  • edited' : ''}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ResponseDetailScreen(response: r)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}