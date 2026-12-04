import 'dart:io';
import '../../../core/network/api_client.dart';
import '../../../core/utils/form_frequency.dart';
import '../models/form_item_model.dart';
import '../models/form_visibility.dart';
import '../models/form_widget_model.dart';

class ShareUser {
  final String id;
  final String name;
  final String email;
  final String role;

  const ShareUser({required this.id, required this.name, required this.email, required this.role});

  factory ShareUser.fromJson(Map<String, dynamic> j) => ShareUser(
    id: '${j['id']}',
    name: '${j['name'] ?? ''}',
    email: '${j['email'] ?? ''}',
    role: '${j['role'] ?? ''}',
  );
}

class ShareDepartment {
  final String id;
  final String name;
  final List<ShareUser> users;

  const ShareDepartment({required this.id, required this.name, required this.users});
}

/// People of the team grouped by department (for the sharing pickers).
class ShareTargets {
  final List<ShareDepartment> departments;
  final List<ShareUser> noDepartment;

  const ShareTargets({required this.departments, required this.noDepartment});
}

/// All calls about forms: list, open, save, share, delete, fill.
class FormService {
  static List<Map<String, dynamic>> _maps(dynamic list) =>
      ((list as List?) ?? const []).map((e) => Map<String, dynamic>.from(e)).toList();

  static Future<List<FormItem>> list() async {
    final res = await ApiClient.get('forms');
    return _maps(res['data']).map(FormItem.fromJson).toList();
  }

  static Future<FormDetail> get(String id) async {
    final res = await ApiClient.get('forms/$id');
    return FormDetail.fromJson(Map<String, dynamic>.from(res['data']));
  }

  /// returns the new form id
  static Future<String> create({
    required String name,
    required List<FormWidgetModel> widgets,
    required FormVisibility visibility,
    required FrequencyRule frequency,
    required bool publish,
  }) async {
    final res = await ApiClient.post('forms', body: {
      'form_name': name,
      'form': widgets.map((w) => w.toJson()).toList(),
      'visibility': visibility.toJson(),
      'frequency': frequency.toJson(),
      'publish_status': publish ? 'published' : 'draft',
      'schema_version': 1,
    });
    return '${res['data']['form_id']}';
  }

  static Future<void> update(
      String id, {
        required String name,
        required List<FormWidgetModel> widgets,
        required FrequencyRule frequency,
        required bool publish,
      }) async {
    await ApiClient.post('forms/$id', body: {
      'form_name': name,
      'form': widgets.map((w) => w.toJson()).toList(),
      'frequency': frequency.toJson(),
      'publish_status': publish ? 'published' : 'draft',
    });
  }

  static Future<void> setVisibility(String id, FormVisibility visibility) async {
    final v = visibility.toJson();
    await ApiClient.post('forms/$id/visibility', body: {
      'type': v['type'],
      'department_ids': v['department_ids'],
      'user_ids': v['user_ids'],
    });
  }

  /// the server refuses (409) when the form already has responses
  static Future<void> delete(String id) async {
    await ApiClient.delete('forms/$id');
  }

  static Future<ShareTargets> shareTargets() async {
    final res = await ApiClient.get('forms/share-targets');
    final data = Map<String, dynamic>.from(res['data']);

    final departments = _maps(data['departments']).map((d) => ShareDepartment(
      id: '${d['id']}',
      name: '${d['name'] ?? ''}',
      users: _maps(d['users']).map(ShareUser.fromJson).toList(),
    ));

    return ShareTargets(
      departments: departments.toList(),
      noDepartment: _maps(data['no_department']).map(ShareUser.fromJson).toList(),
    );
  }

  /// uploads one file for a file widget; returns the path to send as the answer
  static Future<String> uploadFile(
      String formId,
      File file, {
        required String widgetId,
        String? responseId,
      }) async {
    final res = await ApiClient.upload(
      'uploads',
      fileField: 'file',
      file: file,
      fields: {
        'form_id': formId,
        'widget_id': widgetId,
        if (responseId != null)
          'response_id': responseId,
      },
    );

    return '${res['data']['path']}';
  }

  /// answers: {widgetId: value}. Throws ApiException (409 = already submitted this period).
  static Future<void> submit(String formId, Map<String, dynamic> answers) async {
    await ApiClient.post('forms/$formId/responses', body: {'answers': answers});
  }
}