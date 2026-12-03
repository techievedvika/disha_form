import '../../../core/network/api_client.dart';


class RightInfo {
  final String key;
  final String name;
  final String description;
  const RightInfo({required this.key, required this.name, required this.description});
}

/// One person's rights: role defaults, personal overrides and what applies now.
class UserRights {
  final Set<String> defaults;
  final Map<String, bool> overrides;
  final Set<String> effective;

  const UserRights({required this.defaults, required this.overrides, required this.effective});

  factory UserRights.fromJson(Map<String, dynamic> j) => UserRights(
    defaults: ((j['defaults'] as List?) ?? const []).map((e) => '$e').toSet(),
    overrides: {
      for (final o in (j['overrides'] as List?) ?? const []) '${o['right_key']}': o['allowed'] == true,
    },
    effective: ((j['effective'] as List?) ?? const []).map((e) => '$e').toSet(),
  );
}

class RightsService {
  static Future<List<RightInfo>> all() async {
    final res = await ApiClient.get('rights');
    return ((res['data'] as List?) ?? const [])
        .map((e) => RightInfo(
      key: '${e['right_key']}',
      name: '${e['name'] ?? e['right_key']}',
      description: '${e['description'] ?? ''}',
    ))
        .toList();
  }

  static Future<UserRights> forUser(String userId) async {
    final res = await ApiClient.get('users/$userId/rights');
    return UserRights.fromJson(Map<String, dynamic>.from(res['data']));
  }

  /// allowed: true = give, false = take away, null = back to the role default
  static Future<UserRights> set(String userId, String key, bool? allowed) async {
    final res = await ApiClient.post('users/$userId/rights', body: {'right_key': key, 'allowed': allowed});
    return UserRights.fromJson(Map<String, dynamic>.from(res['data']));
  }
}