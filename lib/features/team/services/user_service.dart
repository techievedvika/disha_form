import '../../../core/network/api_client.dart';


class ManagedDept {
  final String id;
  final String name;
  const ManagedDept(this.id, this.name);
}

/// A team member as listed in Manage > Users.
class ManagedUser {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final int roleId;
  final String roleName;
  final bool isActive;
  final List<ManagedDept> departments;

  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.roleId,
    required this.roleName,
    required this.isActive,
    required this.departments,
  });

  factory ManagedUser.fromJson(Map<String, dynamic> j) {
    final role = j['role'] is Map ? Map<String, dynamic>.from(j['role']) : <String, dynamic>{};
    return ManagedUser(
      id: '${j['id']}',
      name: '${j['name'] ?? ''}',
      email: '${j['email'] ?? ''}',
      mobile: '${j['mobile_number'] ?? ''}',
      roleId: int.tryParse('${role['id']}') ?? 4,
      roleName: '${role['name'] ?? ''}',
      isActive: '${j['is_active']}' == '1' || j['is_active'] == true,
      departments: ((j['departments'] as List?) ?? const [])
          .map((d) => ManagedDept('${d['id']}', '${d['name'] ?? ''}'))
          .toList(),
    );
  }
}

class UserPage {
  final List<ManagedUser> items;
  final int currentPage;
  final int lastPage;
  const UserPage(this.items, this.currentPage, this.lastPage);
  bool get hasMore => currentPage < lastPage;
}

class UserService {
  static Future<UserPage> list({String q = '', int page = 1}) async {
    final res = await ApiClient.get('users', query: {
      'page': '$page',
      'per_page': '20',
      if (q.isNotEmpty) 'q': q,
    });
    final meta = res['meta'] is Map ? Map<String, dynamic>.from(res['meta']) : <String, dynamic>{};
    final items = ((res['data'] as List?) ?? const [])
        .map((e) => ManagedUser.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return UserPage(items, int.tryParse('${meta['current_page']}') ?? 1, int.tryParse('${meta['last_page']}') ?? 1);
  }

  static Future<void> create({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required int roleId,
    required List<String> departmentIds,
  }) async {
    await ApiClient.post('users', body: {
      'name': name,
      'email': email,
      'mobile_number': mobile,
      'password': password,
      'role_id': roleId,
      'department_ids': departmentIds.map(int.parse).toList(),
    });
  }

  static Future<void> update(String id, {required String name, required String email, required String mobile, int? roleId}) async {
    await ApiClient.post('users/$id', body: {
      'name': name,
      'email': email,
      'mobile_number': mobile,
      if (roleId != null) 'role_id': roleId,
    });
  }

  static Future<void> setActive(String id, bool active) async {
    await ApiClient.post('users/$id/active', body: {'is_active': active});
  }

  static Future<void> setPassword(String id, String password) async {
    await ApiClient.post('users/$id/password', body: {'password': password});
  }

  static Future<void> setDepartments(String id, List<String> departmentIds) async {
    await ApiClient.post('users/$id/departments', body: {'department_ids': departmentIds.map(int.parse).toList()});
  }
}