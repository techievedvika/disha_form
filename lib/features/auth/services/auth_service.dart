import '../../../core/network/api_client.dart';
import '../../../core/session/session_service.dart';
import '../../../core/session/user_session_model.dart';

class AuthService {
  /// Throws [ApiException]. code == 'EMAIL_NOT_VERIFIED' when the email is not verified yet.
  static Future<UserSession> login(String email, String password) async {
    final res = await ApiClient.post(
      'login',
      body: {'email': email, 'password': password},
      auth: false,
    );

    final session = UserSession.fromApi(Map<String, dynamic>.from(res['data']));
    await SessionService.save(token: '${res['token']}', session: session);
    return session;
  }

  /// body: account_type, name, email, mobile_number, password (+ company{...} for organisation).
  /// Returns the server message.
  static Future<String> register(Map<String, dynamic> body) async {
    final res = await ApiClient.post('register', body: body, auth: false);
    return '${res['message'] ?? 'Registered.'}';
  }

  static Future<String> resendVerification(String email) async {
    final res = await ApiClient.post('resend-verification', body: {'email': email}, auth: false);
    return '${res['message'] ?? 'Email sent.'}';
  }

  /// Gets the latest role and rights. silent = no automatic redirect to login on 401
  /// (used on the splash screen).
  static Future<UserSession> refresh({bool silent = false}) async {
    try {
      final res = await ApiClient.get('me', handle401: !silent);
      final session = UserSession.fromApi(Map<String, dynamic>.from(res['data']));
      await SessionService.updateSession(session);
      return session;
    } on ApiException catch (e) {
      if (silent && e.statusCode == 401) {
        await SessionService.clear();
      }
      rethrow;
    }
  }

  static Future<void> logout() async {
    try {
      await ApiClient.post('logout');
    } catch (_) {
      // log out on the phone even when the server cannot be reached
    }
    await SessionService.clear();
  }
}