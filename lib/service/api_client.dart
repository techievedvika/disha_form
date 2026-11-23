import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/apis/api.dart';

/// Error from the server or the network. [message] is safe to show to the person.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code; // e.g. EMAIL_NOT_VERIFIED
  final Map<String, dynamic>? errors; // field errors of a 422

  ApiException(this.message, {this.statusCode, this.code, this.errors});

  @override
  String toString() => message;
}

/// HTTP client for the /api/v2 endpoints. Sends the Bearer token on every call.
class ApiClient {
  static String? token;

  /// Called when the server says the token is no longer valid (401).
  static void Function()? onUnauthorized;

  static Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) q[k] = '$v';
    });
    return Uri.parse('${Api.v2}$path').replace(queryParameters: q.isEmpty ? null : q);
  }

  static Map<String, String> _headers({bool auth = true, bool json = true}) => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (auth && token != null) 'Authorization': 'Bearer $token',
  };

  static Future<Map<String, dynamic>> get(
      String path, {
        Map<String, dynamic>? query,
        bool auth = true,
        bool handle401 = true,
      }) =>
      _send(() => http.get(_uri(path, query), headers: _headers(auth: auth)), notify: auth && handle401);

  static Future<Map<String, dynamic>> post(
      String path, {
        Map<String, dynamic>? body,
        bool auth = true,
      }) =>
      _send(
            () => http.post(_uri(path), headers: _headers(auth: auth), body: jsonEncode(body ?? {})),
        notify: auth,
      );

  static Future<Map<String, dynamic>> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers()), notify: true);

  /// multipart upload of one file
  static Future<Map<String, dynamic>> upload(
      String path, {
        required String fileField,
        required File file,
        Map<String, String> fields = const {},
      }) =>
      _send(() async {
        final req = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll(_headers(json: false))
          ..fields.addAll(fields)
          ..files.add(await http.MultipartFile.fromPath(fileField, file.path));
        return http.Response.fromStream(await req.send());
      }, notify: true, timeout: const Duration(seconds: 120));

  /// raw bytes (CSV export)
  static Future<List<int>> download(String path, {Map<String, dynamic>? query}) async {
    final res = await _call(
          () => http.get(_uri(path, query), headers: _headers()),
      const Duration(seconds: 120),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) return res.bodyBytes;
    _handle(res, notify: true); // throws
    return const [];
  }

  // ------------------------------------------------------------------

  static Future<http.Response> _call(Future<http.Response> Function() call, Duration timeout) async {
    try {
      return await call().timeout(timeout);
    } on SocketException {
      throw ApiException('No internet connection.');
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please try again.');
    } on http.ClientException {
      throw ApiException('Could not reach the server. Please try again.');
    }
  }

  static Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() call, {
        required bool notify,
        Duration timeout = const Duration(seconds: 30),
      }) async {
    final res = await _call(call, timeout);
    return _handle(res, notify: notify);
  }

  static Map<String, dynamic> _handle(http.Response res, {required bool notify}) {
    Map<String, dynamic> body = {};
    try {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map<String, dynamic>) body = d;
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    if (res.statusCode == 401 && notify && token != null) {
      onUnauthorized?.call();
      throw ApiException('Your session has expired. Please log in again.', statusCode: 401);
    }

    throw ApiException(
      body['message']?.toString() ?? 'Something went wrong (${res.statusCode}).',
      statusCode: res.statusCode,
      code: body['code']?.toString(),
      errors: body['errors'] is Map ? Map<String, dynamic>.from(body['errors']) : null,
    );
  }
}