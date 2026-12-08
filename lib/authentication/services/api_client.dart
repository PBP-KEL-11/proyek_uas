import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:proyek_uas/config.dart';
import 'session_http.dart';


class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}


class ApiClient {
  final CookieRequest cookieRequest = CookieRequest();
  Uri _uri(String path) => Uri.parse('${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/auth/$path/');


  Future<String> _webCsrf() async {
    final r = await sessionHttp.get(_uri('csrf'), headers: {'Accept':'application/json'}).timeout(const Duration(seconds:20));
    if (r.statusCode != 200) {
      throw ApiException(r.statusCode, 'API CSRF gagal (HTTP ${r.statusCode}).');
    }
    final data = jsonDecode(r.body);
    if (data is! Map || data['csrfToken'] is! String) {
      throw const ApiException(403, 'Token CSRF tidak ditemukan.');
    }
    return data['csrfToken'] as String;
  }


  Future<void> _nativeCsrf() async {
    final response = await cookieRequest.get(_uri('csrf').toString());
    if (response is! Map || response['csrfToken'] is! String) {
      throw const ApiException(403, 'Tidak dapat memperoleh token CSRF.');
    }
    cookieRequest.headers['X-CSRFToken'] = response['csrfToken'] as String;
    cookieRequest.headers['Referer'] = '$apiBaseUrl/';
  }


  Future<Map<String, dynamic>> login(String username, String password) async {
    if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp.post(_uri('login'), headers: {'Accept':'application/json','X-CSRFToken':csrf}, body: {'username':username,'password':password}).timeout(const Duration(seconds:20));
      if (r.statusCode == 401) {
        throw const ApiException(401, 'Username atau password salah.');
      }
      if (r.statusCode != 200) {
        throw ApiException(r.statusCode, 'Login gagal (HTTP ${r.statusCode}). Periksa terminal Django.');
      }
      final data = jsonDecode(utf8.decode(r.bodyBytes));
      if (data is! Map || data['status'] != true || data['user'] is! Map) {
        throw const ApiException(400, 'Respons login tidak sesuai format.');
      }
      return Map<String,dynamic>.from(data);
    }
    await _nativeCsrf();
    final response = await cookieRequest.login(_uri('login').toString(), {'username':username,'password':password});
    if (!cookieRequest.loggedIn || response is! Map || response['user'] is! Map) {
      throw const ApiException(401,'Username atau password salah.');
    }
    return Map<String,dynamic>.from(response);
  }


  Future<void> logout() async {
    if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp.post(_uri('logout'), headers: {'Accept':'application/json','X-CSRFToken':csrf}).timeout(const Duration(seconds:20));
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw ApiException(r.statusCode, 'Logout gagal (HTTP ${r.statusCode}).');
      }
      return;
    }
    await _nativeCsrf();
    await cookieRequest.logout(_uri('logout').toString());
  }
}