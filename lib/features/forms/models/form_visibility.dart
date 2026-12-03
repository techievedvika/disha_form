import '../../../core/session/user_session_model.dart';

/// Who a form is shared with. Chosen at creation; the owner, Admin and
/// Super Admin can change it later.
enum VisibilityType {
  all, // everyone in the organization
  department, // one or several departments
  person; // selected people (picked from a list grouped by department)

  static VisibilityType fromString(String? v) => VisibilityType.values
      .firstWhere((t) => t.name == v, orElse: () => VisibilityType.all);

  String get label => switch (this) {
    VisibilityType.all => 'Everyone',
    VisibilityType.department => 'Department-wise',
    VisibilityType.person => 'Person-wise',
  };
}

class FormVisibility {
  final VisibilityType type;
  final List<String> departmentIds; // used when type == department
  final List<String> userIds; // used when type == person

  const FormVisibility({
    this.type = VisibilityType.all,
    this.departmentIds = const [],
    this.userIds = const [],
  });

  factory FormVisibility.fromJson(Map<String, dynamic>? j) => j == null
      ? const FormVisibility()
      : FormVisibility(
    type: VisibilityType.fromString(j['type']?.toString()),
    departmentIds: ((j['department_ids'] as List?) ?? [])
        .map((e) => e.toString())
        .toList(),
    userIds: ((j['user_ids'] as List?) ?? [])
        .map((e) => e.toString())
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'department_ids': type == VisibilityType.department ? departmentIds : [],
    'user_ids': type == VisibilityType.person ? userIds : [],
  };

  /// UI-side check only. The server must enforce visibility.
  bool isVisibleTo(UserSession s) {
    switch (type) {
      case VisibilityType.all:
        return true;
      case VisibilityType.department:
        return departmentIds.any(s.departmentIds.contains);
      case VisibilityType.person:
        return userIds.contains(s.userId);
    }
  }
}