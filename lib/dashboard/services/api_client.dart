import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:proyek_uas/authentication/services/session_http.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:proyek_uas/config.dart';
import 'package:proyek_uas/authentication/services/api_client.dart' as auth;

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this.authApi);

  final auth.ApiClient authApi;

  static const Duration _timeout = Duration(seconds: 20);

  String get baseUrl => apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Uri _csrfUri() => _uri('/api/auth/csrf/');

  /// Header untuk request ke dashboard. Di web cookie diurus BrowserClient,
  /// sedangkan di Android/iOS cookie diambil dari sesi [authApi].
  Future<Map<String, String>> _headers({bool write = false}) async {
    if (kIsWeb) {
      final headers = <String, String>{'Accept': 'application/json'};
      if (write) {
        final response =
            await sessionHttp.get(_csrfUri(), headers: headers).timeout(_timeout);
        final data = _tryDecode(response.bodyBytes);
        if (data is! Map || data['csrfToken'] is! String) {
          throw const ApiException(
            403,
            'Token CSRF tidak ditemukan. Silakan login ulang.',
          );
        }
        headers['X-CSRFToken'] = data['csrfToken'] as String;
        headers['Referer'] = '$baseUrl/';
      }
      return headers;
    }

    await authApi.cookieRequest.init();
    if (!authApi.cookieRequest.loggedIn) {
      throw const ApiException(401, 'Silakan login terlebih dahulu.');
    }

    String? csrf;
    if (write) {
      final result = await authApi.cookieRequest
          .get(_csrfUri().toString())
          .timeout(_timeout);
      if (result is! Map || result['csrfToken'] is! String) {
        throw const ApiException(
          403,
          'Sesi berakhir. Silakan login ulang.',
        );
      }
      csrf = result['csrfToken'] as String;
    }

    final cookie = authApi.cookieRequest.headers['cookie'] ??
        authApi.cookieRequest.headers['Cookie'];
    return {
      'Accept': 'application/json',
      if (cookie != null) 'Cookie': cookie,
      if (csrf != null) 'X-CSRFToken': csrf,
      if (csrf != null) 'Referer': '$baseUrl/',
    };
  }

  dynamic _tryDecode(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } catch (_) {
      return null;
    }
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 204) return null;

    final data = _tryDecode(response.bodyBytes);
    if (data == null) {
      throw ApiException(
        response.statusCode,
        'Server tidak mengirim JSON (${response.statusCode}). Periksa URL API.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const ApiException(
        403,
        'Sesi tidak valid atau akses ditolak. Silakan login ulang.',
      );
    }
    final detail = data is Map ? (data['detail'] ?? data['message']) : null;
    throw ApiException(
      response.statusCode,
      detail?.toString() ?? 'Permintaan gagal (${response.statusCode}).',
    );
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final write = method != 'GET';
    final headers = await _headers(write: write);
    final request = http.Request(method, _uri(path))
      ..headers.addAll(headers);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final streamed = await sessionHttp.send(request).timeout(_timeout);
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  Future<List<Greentrack>> getGreentrackList() async {
    final data = await _send('GET', '/dashboard/api/v1/dashboard/');
    final rows = data is List ? data : (data is Map ? data['results'] : null);
    if (rows is! List) {
      throw const ApiException(500, 'Format daftar GreenTrack tidak sesuai.');
    }
    return [
      for (final item in rows)
        if (item is Map) Greentrack.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<Greentrack> greentrackDetails(String userID) async {
    final data =
        await _send('GET', '/dashboard/api/v1/dashboard/$userID/');
    if (data is! Map) {
      throw const ApiException(500, 'Format detail GreenTrack tidak sesuai.');
    }
    return Greentrack.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Greentrack> createGreentrack({
    required String nickname,
    required String description,
  }) async {
    final data = await _send(
      'POST',
      '/dashboard/api/v1/dashboard/',
      body: {
        'greentrack_nickname': nickname,
        'greentrack_description': description,
        'current_xp': 0,
        'xp_max': 250,
        'level_number': 1,
        'current_level': 'Novice Gardener',
        'active_badge': 'Tidak Ada Badge Aktif',
      },
    );

    final row = data is List ? (data.isEmpty ? null : data.first) : data;
    if (row is! Map) {
      throw const ApiException(500, 'Format respons GreenTrack tidak sesuai.');
    }
    return Greentrack.fromJson(Map<String, dynamic>.from(row));
  }
}
