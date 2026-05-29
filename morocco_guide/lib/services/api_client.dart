import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/session_user.dart';

class ApiClient {
  ApiClient._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const String _tokenKey = 'session_token';
  static const String _userKey = 'session_user';

  static final StreamController<SessionUser?> _authController = StreamController<SessionUser?>.broadcast();

  static String? _token;
  static SessionUser? _currentUser;

  static SessionUser? get currentUser => _currentUser;
  static String? get token => _token;
  static Stream<SessionUser?> get authChanges => _authController.stream;

  static Uri _uri(String path, [Map<String, dynamic>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse(baseUrl + normalized).replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
  }

  static Map<String, String> _headers({bool auth = true}) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Map<String, String> headers({bool auth = true, String? contentType}) {
    final headers = auth ? _headers(auth: auth) : <String, String>{};
    if (contentType != null) headers['Content-Type'] = contentType;
    return headers;
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (userJson != null && userJson.isNotEmpty) {
      _currentUser = SessionUser.fromMap(jsonDecode(userJson) as Map<String, dynamic>);
    }
    // Avoid a half-restored session: user present without token means the backend will reject protected routes.
    if ((_token == null || _token!.isEmpty) && _currentUser != null) {
      _currentUser = null;
      await prefs.remove(_userKey);
    }
    _authController.add(_currentUser);
  }

  static Future<void> _saveSession(String token, SessionUser user) async {
    final prefs = await SharedPreferences.getInstance();
    _token = token;
    _currentUser = user;
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
    _authController.add(_currentUser);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = null;
    _currentUser = null;
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    _authController.add(_currentUser);
  }

  static Future<void> updateCurrentUser(SessionUser user) async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = user;
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
    _authController.add(_currentUser);
  }

  static Future<void> setSession(String token, SessionUser user) => _saveSession(token, user);

  static Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query, bool auth = true}) async {
    final resp = await http.get(_uri(path, query), headers: _headers(auth: auth));
    return _decodeResponse(resp);
  }

  static Future<Map<String, dynamic>> postJson(String path, {Object? body, bool auth = true}) async {
    final resp = await http.post(_uri(path), headers: _headers(auth: auth), body: jsonEncode(body ?? {}));
    return _decodeResponse(resp);
  }

  static Future<Map<String, dynamic>> patchJson(String path, {Object? body, bool auth = true}) async {
    final resp = await http.patch(_uri(path), headers: _headers(auth: auth), body: jsonEncode(body ?? {}));
    return _decodeResponse(resp);
  }

  static Future<Map<String, dynamic>> deleteJson(String path, {bool auth = true}) async {
    final resp = await http.delete(_uri(path), headers: _headers(auth: auth));
    return _decodeResponse(resp);
  }

  static Map<String, dynamic> _decodeResponse(http.Response resp) {
    final body = resp.body.isEmpty ? <String, dynamic>{} : jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      if (resp.statusCode == 401) {
        // Auto-clear stale sessions (common after DB reset/import) so the app can force a clean re-login.
        clearSession();
      }
      throw Exception((body['error'] ?? 'Request failed').toString());
    }
    return body;
  }
}
