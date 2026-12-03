import 'dart:io';
import '../../../core/network/api_client.dart';

class CompanyService {
  /// All fields and file urls of the company profile (PAN / account number masked for an Admin).
  static Future<Map<String, dynamic>> get() async {
    final res = await ApiClient.get('company');
    return Map<String, dynamic>.from(res['data']);
  }

  /// Sends only the fields given; returns the fresh profile.
  static Future<Map<String, dynamic>> update(Map<String, dynamic> changes) async {
    final res = await ApiClient.post('company', body: changes);
    return Map<String, dynamic>.from(res['data']);
  }

  /// field: logo | pan_file | com_reg_file | twelve_a_file | eighty_g_file | fcra_file | csr_file | gstin_file
  static Future<String> uploadFile(String field, File file) async {
    final res = await ApiClient.upload('company/files', fileField: 'file', file: file, fields: {'field': field});
    return '${res['data']['url']}';
  }
}