import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/user_session_model.dart';
import '../../service/api_client.dart';
import '../../service/session_service.dart';
import '../../service/user_service.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import 'user_rights_screen.dart';

/// Manage > Rights: search a person, then open their switches.
class RightsScreen extends StatefulWidget {
  const RightsScreen({super.key});

  @override
  State<RightsScreen> createState() => _RightsScreenState();
}

class _RightsScreenState extends State<RightsScreen> {
  final List<ManagedUser> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String _q = '';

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
      final p = await UserService.list(q: _q);
      _items
        ..clear()
        ..addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load people.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _more() async {
    setState(() => _loadingMore = true);
    try {
      final p = await UserService.list(q: _q, page: _page + 1);
      _items.addAll(p.items);
      _page = p.currentPage;
      _hasMore = p.hasMore;
    } catch (_) {}
    if (mounted) setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final me = SessionService.current!;
    // the Super Admin and yourself cannot be changed
    final people = _items.where((u) => u.roleId != 1 && u.id != me.userId).toList();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Rights'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search person',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (v) {
                _q = v.trim();
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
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
              child: people.isEmpty
                  ? ListView(children: [
                const SizedBox(height: 120),
                Center(child: Text('No people found', style: GoogleFonts.poppins(color: Colors.grey.shade600))),
              ])
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: people.length + (_hasMore ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == people.length) {
                    return Center(
                      child: _loadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: _more, child: const Text('Load more')),
                    );
                  }
                  final u = people[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: ListTile(
                      title: Text(u.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      subtitle: Text('${u.roleName}  •  ${u.email}', style: GoogleFonts.poppins(fontSize: 12)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => UserRightsScreen(user: u)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}