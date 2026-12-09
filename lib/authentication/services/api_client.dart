import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:proyek_uas/config.dart';
import 'session_http.dart';
import 'package:image_picker/image_picker.dart';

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
      if (data is! Map || data['status'] != 'success' || data['user'] is! Map) {
        throw const ApiException(400, 'Respons login tidak sesuai format.');
      }
      return Map<String,dynamic>.from(data);
    }
    await _nativeCsrf();
    final response = await cookieRequest.login(_uri('login').toString(), {'username':username,'password':password});
    if (!cookieRequest.loggedIn || response is! Map || response['user'] is! Map) {
      throw const ApiException(401,'Username atau password salah.');
    }
    // login() di Django merotasi token CSRF, jadi ambil token yang baru.
    await _nativeCsrf();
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

  Future<void> deleteAccount() async {
    if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp
          .delete(_uri('delete-account'), headers: {
            'Accept': 'application/json',
            'X-CSRFToken': csrf,
          })
          .timeout(const Duration(seconds: 20));
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw ApiException(r.statusCode, 'Gagal menghapus akun (HTTP ${r.statusCode}).');
      }
      return;
    }
    await _nativeCsrf();
    final headers = Map<String, String>.from(cookieRequest.headers)
      ..removeWhere((k, _) => k.toLowerCase() == 'content-type');
    final r = await http
        .delete(_uri('delete-account'), headers: headers)
        .timeout(const Duration(seconds: 20));
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw ApiException(r.statusCode, 'Gagal menghapus akun (HTTP ${r.statusCode}).');
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String fullName,
    required String password1,
    required String password2,
  }) async {
    final body = {
      'username': username,
      'email': email,
      'full_name': fullName,
      'password1': password1,
      'password2': password2,
    };

    if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp.post(
        _uri('register'),
        headers: {'Accept': 'application/json', 'X-CSRFToken': csrf},
        body: body,
      ).timeout(const Duration(seconds: 20));

      final data = jsonDecode(utf8.decode(r.bodyBytes));
      if (r.statusCode == 400) {
        throw ApiException(400, _firstFormError(data));
      }
      if (r.statusCode != 201) {
        throw ApiException(r.statusCode, 'Registrasi gagal (HTTP ${r.statusCode}).');
      }
      if (data is! Map || data['user'] is! Map) {
        throw const ApiException(400, 'Respons register tidak sesuai format.');
      }
      return Map<String, dynamic>.from(data);
    }

    await _nativeCsrf();
    final response = await cookieRequest.post(_uri('register').toString(), body);
    if (response is! Map || response['user'] is! Map) {
      throw ApiException(400, _firstFormError(response));
    }
    await _nativeCsrf();
    return Map<String, dynamic>.from(response);
  }


  Future<Map<String, dynamic>> me() async {
    if (kIsWeb) {
      final r = await sessionHttp
          .get(_uri('me'), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) {
        throw ApiException(r.statusCode, 'Sesi tidak valid.');
      }
      final data = jsonDecode(utf8.decode(r.bodyBytes));
      if (data is! Map) {
        throw const ApiException(400, 'Respons profil tidak sesuai format.');
      }
      return Map<String, dynamic>.from(data);
    }

    final response = await cookieRequest.get(_uri('me').toString());
    if (response is! Map || response['id'] == null) {
      throw const ApiException(401, 'Sesi tidak valid.');
    }
    return Map<String, dynamic>.from(response);
  }


  Future<void> forgotPassword(String email) async {
    final body = {'email': email};

    if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp.post(
        _uri('forgot-password'),
        headers: {'Accept': 'application/json', 'X-CSRFToken': csrf},
        body: body,
      ).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) {
        throw ApiException(r.statusCode, 'Gagal mengirim email reset (HTTP ${r.statusCode}).');
      }
      return;
    }

    await _nativeCsrf();
    final response = await cookieRequest.post(_uri('forgot-password').toString(), body);
    if (response is! Map || response['status'] != 'success') {
      throw const ApiException(400, 'Gagal mengirim email reset.');
    }
  }


  /// PATCH /api/auth/me/ — perbarui data profil user yang sedang login.
  Future<Map<String, dynamic>> updateProfile(Map<String, String> fields, {XFile? photo, bool removePhoto = false}) async {
    final mergedFields = {
      ...fields,
      if (removePhoto && photo == null) 'remove_photo': 'true',
    };
    final int status;
    final dynamic data;

    if (photo != null) {
    final bytes = await photo.readAsBytes();
    final multipartFile = http.MultipartFile.fromBytes(
      'photo',
      bytes,
      filename: photo.name,
    );

      if (kIsWeb) {
        final csrf = await _webCsrf();
        final request = http.MultipartRequest('PATCH', _uri('me'))
          ..headers['Accept'] = 'application/json'
          ..headers['X-CSRFToken'] = csrf
          ..fields.addAll(mergedFields)
          ..files.add(multipartFile);
        final streamed =
            await sessionHttp.send(request).timeout(const Duration(seconds: 20));
        final r = await http.Response.fromStream(streamed);
        status = r.statusCode;
        data = _decode(r.bodyBytes);
      } else {
        await _nativeCsrf();
        final headers = Map<String, String>.from(cookieRequest.headers)
          ..removeWhere((k, _) => k.toLowerCase() == 'content-type');
        headers['Accept'] = 'application/json';
        final request = http.MultipartRequest('PATCH', _uri('me'))
          ..headers.addAll(headers)
          ..fields.addAll(mergedFields)
          ..files.add(multipartFile);
        final streamed =
            await request.send().timeout(const Duration(seconds: 30));
        final r = await http.Response.fromStream(streamed);
        status = r.statusCode;
        data = _decode(r.bodyBytes);
      }
    } else if (kIsWeb) {
      final csrf = await _webCsrf();
      final r = await sessionHttp.patch(
        _uri('me'),
        headers: {'Accept': 'application/json', 'X-CSRFToken': csrf},
        body: mergedFields,
      ).timeout(const Duration(seconds: 20));
      status = r.statusCode;
      data = _decode(r.bodyBytes);
    } else {
      await _nativeCsrf();
      final headers = Map<String, String>.from(cookieRequest.headers)
        ..removeWhere((k, _) => k.toLowerCase() == 'content-type');
      headers['Accept'] = 'application/json';
      final r = await http
          .patch(_uri('me'), headers: headers, body: mergedFields)
          .timeout(const Duration(seconds: 20));
      status = r.statusCode;
      data = _decode(r.bodyBytes);
    }

    if (status == 400) {
      throw ApiException(
        400,
        _firstFormError(data, fallback: 'Gagal memperbarui profil. Periksa data yang dimasukkan.'),
      );
    }
    if (status == 401 || status == 403) {
      throw ApiException(status, 'Sesi berakhir atau token tidak valid. Coba login ulang.');
    }
    if (status != 200) {
      throw ApiException(status, 'Gagal memperbarui profil (HTTP $status).');
    }
    if (data is! Map || data['user'] is! Map) {
      throw const ApiException(400, 'Respons profil tidak sesuai format.');
    }
    return Map<String, dynamic>.from(data);
  }

  dynamic _decode(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } catch (_) {
      return null;
    }
  }

  String _firstFormError(
    dynamic data, {
    String fallback = 'Registrasi gagal. Periksa data yang dimasukkan.',
  }) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final fieldErrors in errors.values) {
          if (fieldErrors is List && fieldErrors.isNotEmpty) {
            final first = fieldErrors.first;
            if (first is Map && first['message'] != null) {
              return first['message'].toString();
            }
          }
        }
      }
    }
    return fallback;
  }
}
