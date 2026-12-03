import 'package:equatable/equatable.dart';

/// Right keys. They must match the `rights` table on the server.
/// The app checks RIGHTS (session.has(...)), never role names.
abstract final class Rights {
  static const formCreate = 'form.create';
  static const formFill = 'form.fill';
  static const formEdit = 'form.edit';
  static const formShare = 'form.share';
  static const formDelete = 'form.delete';
  static const responseView = 'response.view';
  static const responseEdit = 'response.edit';
  static const userCreate = 'user.create';
  static const userManage = 'user.manage';
  static const departmentManage = 'department.manage';
  static const adminCreate = 'admin.create';
  static const rightsManage = 'rights.manage';
  static const companyManage = 'company.manage';
}

enum UserRole {
  superAdmin,
  admin,
  head,
  user;

  /// 1 Super Admin, 2 Admin, 3 Head, 4 User. Unknown falls back to user (least privilege).
  static UserRole fromId(int? id) => switch (id) {
    1 => UserRole.superAdmin,
    2 => UserRole.admin,
    3 => UserRole.head,
    _ => UserRole.user,
  };

  int get id => index + 1;
}

class DepartmentModel extends Equatable {
  final String id;
  final String name;

  const DepartmentModel({required this.id, required this.name});

  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      DepartmentModel(id: json['id'].toString(), name: '${json['name'] ?? ''}');

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

class CompanyInfo extends Equatable {
  final String id;
  final String name;
  final String? logo;

  const CompanyInfo({required this.id, required this.name, this.logo});

  factory CompanyInfo.fromJson(Map<String, dynamic> json) => CompanyInfo(
    id: '${json['id']}',
    name: '${json['company_name'] ?? ''}',
    logo: json['logo']?.toString(),
  );

  Map<String, dynamic> toJson() => {'id': id, 'company_name': name, 'logo': logo};

  @override
  List<Object?> get props => [id, name, logo];
}

/// The logged-in person. Same shape as the `data` of /v2/login and /v2/me.
class UserSession extends Equatable {
  final String userId;
  final String name;
  final String email;
  final String? mobileNumber;
  final String accountType; // individual | organisation
  final String tenantId;
  final UserRole role;
  final String roleName;
  final Set<String> rights;
  final List<DepartmentModel> departments;
  final CompanyInfo? company;

  const UserSession({
    required this.userId,
    required this.name,
    required this.email,
    required this.accountType,
    required this.tenantId,
    required this.role,
    required this.roleName,
    required this.rights,
    this.mobileNumber,
    this.departments = const [],
    this.company,
  });

  bool has(String right) => rights.contains(right);

  bool hasAny(Iterable<String> list) => list.any(rights.contains);

  bool get isIndividual => accountType == 'individual';

  Set<String> get departmentIds => departments.map((d) => d.id).toSet();

  bool get isAdminLevel => role == UserRole.superAdmin || role == UserRole.admin;

  /// Super Admin / Admin see every form of the team.
  bool get canSeeAllForms => isAdminLevel;

  /// Show the "Manage" tab only when the person can manage something.
  bool get showManageTab => hasAny(const [
    Rights.userCreate,
    Rights.userManage,
    Rights.departmentManage,
    Rights.rightsManage,
    Rights.companyManage,
  ]);

  factory UserSession.fromApi(Map<String, dynamic> data) {
    final user = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    final role = Map<String, dynamic>.from((data['role'] as Map?) ?? {});
    final company = data['company'] as Map?;

    return UserSession(
      userId: '${user['id']}',
      name: '${user['name'] ?? ''}',
      email: '${user['email'] ?? ''}',
      mobileNumber: user['mobile_number']?.toString(),
      accountType: '${user['account_type'] ?? ''}',
      tenantId: '${user['tenant_id'] ?? ''}',
      role: UserRole.fromId(int.tryParse('${role['id']}')),
      roleName: '${role['name'] ?? ''}',
      rights: ((data['rights'] as List?) ?? []).map((e) => e.toString()).toSet(),
      departments: ((data['departments'] as List?) ?? [])
          .map((e) => DepartmentModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      company: company == null ? null : CompanyInfo.fromJson(Map<String, dynamic>.from(company)),
    );
  }

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession.fromApi(json);

  Map<String, dynamic> toJson() => {
    'user': {
      'id': userId,
      'name': name,
      'email': email,
      'mobile_number': mobileNumber,
      'account_type': accountType,
      'tenant_id': tenantId,
    },
    'role': {'id': role.id, 'name': roleName},
    'rights': rights.toList(),
    'departments': departments.map((d) => d.toJson()).toList(),
    'company': company?.toJson(),
  };

  @override
  List<Object?> get props =>
      [userId, name, email, mobileNumber, accountType, tenantId, role, roleName, rights, departments, company];
}