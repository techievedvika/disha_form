import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/network/api_client.dart';
import '../models/response_model.dart';


class ResponseService {
  static ResponsePage _page(Map res, {String? formId, String? formName}) {
    final meta = res['meta'] is Map ? Map<String, dynamic>.from(res['meta']) : <String, dynamic>{};
    final items = ((res['data'] as List?) ?? const [])
        .map((e) => ResponseItem.fromJson(Map<String, dynamic>.from(e), formId: formId, formName: formName))
        .toList();

    return ResponsePage(
      items,
      int.tryParse('${meta['current_page']}') ?? 1,
      int.tryParse('${meta['last_page']}') ?? 1,
    );
  }

  /// The person's own past submissions (read only).
  static Future<ResponsePage> mine({int page = 1}) async {
    final res = await ApiClient.get('my-responses', query: {'page': '$page', 'per_page': '20'});
    return _page(res);
  }

  /// All responses of one form (owner / response.view).
  static Future<ResponsePage> forForm(String formId, String formName, {int page = 1}) async {
    final res = await ApiClient.get('forms/$formId/responses', query: {'page': '$page', 'per_page': '20'});
    return _page(res, formId: formId, formName: formName);
  }

  /// Replaces the answers of a response (owner / response.edit).
  static Future<void> update(String responseId, Map<String, dynamic> answers) async {
    await ApiClient.post('responses/$responseId', body: {'answers': answers});
  }

  /// Downloads the CSV, then opens the share sheet (save / send / open in a sheet app).
  static Future<void> exportCsv(String formId, String formName) async {
    final bytes = await ApiClient.download('forms/$formId/responses/export');

    final safe = formName.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase();
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/responses-$safe-$stamp.csv');
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles([XFile(file.path, mimeType: 'text/csv')]);
  }
}