import '../../../core/network/api_client.dart';

class DepartmentItem {
  final String id;
  final String name;
  final bool isActive;
  final int memberCount;

  const DepartmentItem({required this.id, required this.name, required this.isActive, required this.memberCount});

  factory DepartmentItem.fromJson(Map<String, dynamic> j) => DepartmentItem(
    id: '${j['id']}',
    name: '${j['name'] ?? ''}',
    isActive: '${j['is_active']}' == '1' || j['is_active'] == true,
    memberCount: int.tryParse('${j['member_count']}') ?? 0,
  );
}

class DepartmentService {
  /// [includeInactive] only works for people with department.manage
  static Future<List<DepartmentItem>> list({bool includeInactive = false}) async {
    final res = await ApiClient.get('departments', query: includeInactive ? {'include_inactive': '1'} : null);
    return ((res['data'] as List?) ?? const [])
        .map((e) => DepartmentItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> create(String name) async {
    await ApiClient.post('departments', body: {'name': name});
  }

  static Future<void> rename(String id, String name) async {
    await ApiClient.post('departments/$id', body: {'name': name});
  }

  /// departments are never deleted, only switched off
  static Future<void> setActive(String id, bool active) async {
    await ApiClient.post('departments/$id/active', body: {'is_active': active});
  }
}