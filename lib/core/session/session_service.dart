// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../data/models/user_session_model.dart';
//
// /// Stores the logged-in user's session (role, org, departments) locally.
// /// The server must still enforce permissions; this is for UI only.
// class SessionService {
//   static const _key = 'user_session';
//
//   static Future<void> save(UserSession s) async {
//     final p = await SharedPreferences.getInstance();
//     await p.setString(_key, jsonEncode(s.toJson()));
//     // keep legacy keys used by existing screens
//     await p.setString('user_id', s.userId);
//     await p.setString('user_mail', s.email);
//   }
//
//   static Future<UserSession?> load() async {
//     final p = await SharedPreferences.getInstance();
//     final raw = p.getString(_key);
//     if (raw == null) return null;
//     try {
//       return UserSession.fromJson(jsonDecode(raw));
//     } catch (_) {
//       return null;
//     }
//   }
//
//   static Future<void> clear() async {
//     final p = await SharedPreferences.getInstance();
//     await p.remove(_key);
//     await p.remove('user_id');
//     await p.remove('user_mail');
//   }
// }
import 'dart:convert';
import 'package:disha_form/core/session/user_session_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';


/// Keeps the login token and the session (role, rights, departments) on the phone.
/// The server still checks every action: this is only for showing the right screens.
class SessionService {
  static const _tokenKey = 'auth_token';
  static const _sessionKey = 'user_session';

  /// the logged-in person (null when logged out)
  static UserSession? current;

  static Future<UserSession?> load() async {
    final p = await SharedPreferences.getInstance();
    final token = p.getString(_tokenKey);
    final raw = p.getString(_sessionKey);

    if (token == null || raw == null) {
      current = null;
      ApiClient.token = null;
      return null;
    }

    try {
      current = UserSession.fromJson(Map<String, dynamic>.from(jsonDecode(raw)));
      ApiClient.token = token;
      return current;
    } catch (_) {
      await clear();
      return null;
    }
  }

  static Future<void> save({required String token, required UserSession session}) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_tokenKey, token);
    await _writeSession(p, session);
    ApiClient.token = token;
    current = session;
  }

  /// after /me: new role / rights, same token
  static Future<void> updateSession(UserSession session) async {
    final p = await SharedPreferences.getInstance();
    await _writeSession(p, session);
    current = session;
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_tokenKey);
    await p.remove(_sessionKey);
    await p.remove('user_id');
    await p.remove('user_mail');
    ApiClient.token = null;
    current = null;
  }

  static Future<void> _writeSession(SharedPreferences p, UserSession s) async {
    await p.setString(_sessionKey, jsonEncode(s.toJson()));
    // old screens (form builder) still read these
    await p.setString('user_id', s.userId);
    await p.setString('user_mail', s.email);
  }
}