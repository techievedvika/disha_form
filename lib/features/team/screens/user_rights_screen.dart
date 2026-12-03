import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../services/rights_service.dart';
import '../services/user_service.dart';

/// One switch per right for one person. "Create forms" is shown first.
class UserRightsScreen extends StatefulWidget {
  final ManagedUser user;
  const UserRightsScreen({super.key, required this.user});

  @override
  State<UserRightsScreen> createState() => _UserRightsScreenState();
}

class _UserRightsScreenState extends State<UserRightsScreen> {
  List<RightInfo> _all = [];
  UserRights? _rights;
  bool _loading = true;
  String? _busyKey;
  String? _error;

  UserSession get _me => SessionService.current!;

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
      final all = await RightsService.all();
      final r = await RightsService.forUser(widget.user.id);

      // form.create first, the rest in server order
      _all = [
        ...all.where((a) => a.key == Rights.formCreate),
        ...all.where((a) => a.key != Rights.formCreate),
      ];
      _rights = r;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load rights.';
    }
    if (mounted) setState(() => _loading = false);
  }

  /// You cannot give what you do not have; admin.create is for the Super Admin only.
  bool _mayGive(String key) {
    if (key == Rights.adminCreate) return _me.role == UserRole.superAdmin;
    return _me.has(key);
  }

  Future<void> _set(String key, bool? allowed) async {
    setState(() => _busyKey = key);
    try {
      final r = await RightsService.set(widget.user.id, key, allowed);
      if (mounted) setState(() => _rights = r);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not change the right')));
      }
    }
    if (mounted) setState(() => _busyKey = null);
  }

  @override
  Widget build(BuildContext context) {
    final r = _rights;

    return Scaffold(
      appBar: CustomAppBar(title: widget.user.name),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || r == null
          ? Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error ?? 'Could not load rights.'),
          TextButton(onPressed: _load, child: const Text('Try again')),
        ]),
      )
          : ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              '${widget.user.roleName}  •  ${widget.user.email}',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          ..._all.map((info) {
            final on = r.effective.contains(info.key);
            final custom = r.overrides.containsKey(info.key);
            // turning ON needs the right yourself; turning OFF is always fine
            final canToggle = _busyKey == null && (on || _mayGive(info.key));

            return SwitchListTile(
              value: on,
              onChanged: canToggle ? (v) => _set(info.key, v) : null,
              title: Text(info.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              subtitle: Text(
                [if (info.description.isNotEmpty) info.description, if (custom) 'Custom for this person'].join('\n'),
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              secondary: custom
                  ? IconButton(
                icon: const Icon(Icons.restart_alt),
                tooltip: 'Back to role default',
                onPressed: _busyKey == null ? () => _set(info.key, null) : null,
              )
                  : null,
            );
          }),
        ],
      ),
    );
  }
}