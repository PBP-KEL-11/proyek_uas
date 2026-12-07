import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:proyek_uas/config.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the Tanamin Django REST Framework backend.
///
/// Login uses a session cookie (not a token). The cookie is kept in memory by
/// this object and sent with every request, so the whole app must share ONE
/// ApiClient instance (created once in main.dart).
///
/// Limitation: this works on Android, iOS, and desktop. On Flutter Web the
/// browser manages cookies, so this approach does not work there.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  String? _sessionCookie; // example value: "sessionid=abc123"

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers() => {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
    if (_sessionCookie != null) 'Cookie': _sessionCookie!,
  };

  // ==============================================================
  // ======================== AUTH ================================
  // ==============================================================

  /// POST /api/auth/login/ with {'username', 'password'}.
  /// On success the server replies {status, message, user} and sets the
  /// sessionid cookie. Returns the decoded body.
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _client.post(
      _uri('/api/auth/login/'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );

    _ensureSuccess(response);
    _saveCookie(response);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// POST /api/auth/logout/ with the session cookie.
  /// The local cookie is always cleared, even if the request fails.
  Future<void> logout() async {
    try {
      final response = await _client.post(
        _uri('/api/auth/logout/'),
        headers: _headers(),
      );
      _ensureSuccess(response);
    } finally {
      _sessionCookie = null;
    }
  }

  // ==============================================================
  // ======================== HELPERS =============================
  // ==============================================================

  /// Reads sessionid from the Set-Cookie header. Django sends an empty
  /// sessionid on logout, which means the cookie must be dropped.
  void _saveCookie(http.Response response) {
    final raw = response.headers['set-cookie'];
    if (raw == null) return;

    final match = RegExp(r'sessionid=([^;,\s]*)').firstMatch(raw);
    if (match == null) return;

    final value = match.group(1)!.replaceAll('"', '');
    _sessionCookie = value.isEmpty ? null : 'sessionid=$value';
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, _messageFrom(response));
  }

  /// Extracts a readable message from {"message": ...} or {"detail": ...}.
  String _messageFrom(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final message = body['message'] ?? body['detail'];
        if (message != null) return message.toString();
      }
    } catch (_) {
      // body is not JSON, for example an HTML error page
    }
    return 'Request failed (status ${response.statusCode})';
  }
}
