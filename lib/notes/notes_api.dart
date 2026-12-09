import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import 'note.dart';
import '../authentication/services/session_http.dart';

class NotesException implements Exception {
  final String message;
  const NotesException(this.message);
  @override
  String toString() => message;
}

class NotesApi {
  final CookieRequest session;
  NotesApi(this.session);
  Uri _uri([String suffix = '']) => Uri.parse(
    '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/notes/$suffix',
  );
  Future<Map<String, String>> _headers({bool write = false}) async {
    if (kIsWeb) {
      final headers = <String, String>{'Accept': 'application/json'};
      if (write) {
        final r = await sessionHttp
            .get(_uri('csrf/'), headers: headers)
            .timeout(const Duration(seconds: 20));
        final result = _decode(r);
        if (result is! Map || result['csrfToken'] is! String) {
          throw const NotesException(
            'Token CSRF tidak ditemukan. Silakan login ulang.',
          );
        }
        headers['X-CSRFToken'] = result['csrfToken'] as String;
      }
      return headers;
    }
    await session.init();
    if (!session.loggedIn || session.cookies['sessionid'] == null) {
      throw const NotesException('Silakan login terlebih dahulu.');
    }
    String? csrf;
    if (write) {
      final result = await session
          .get(_uri('csrf/').toString())
          .timeout(const Duration(seconds: 20));
      if (result is! Map || result['csrfToken'] is! String) {
        throw const NotesException('Sesi berakhir. Silakan login ulang.');
      }
      csrf = result['csrfToken'] as String;
    }
    return {
      'Accept': 'application/json',
      'Cookie': session.cookies.entries
          .where((e) => e.key == 'sessionid' || e.key == 'csrftoken')
          .map((e) => '${e.key}=${e.value.value}')
          .join('; '),
      if (csrf != null) 'X-CSRFToken': csrf,
      if (csrf != null) 'Referer': _uri().toString(),
    };
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 204) return null;
    dynamic data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw NotesException(
        'Server tidak mengirim JSON (${response.statusCode}). Periksa URL API.',
      );
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const NotesException(
        'Sesi tidak valid atau akses ditolak. Silakan login ulang.',
      );
    }
    if (response.statusCode == 404)
      throw const NotesException('Catatan tidak ditemukan.');
    if (response.statusCode == 400 && data is Map) {
      throw NotesException(
        data.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
      );
    }
    throw NotesException(
      'Permintaan gagal (${response.statusCode}). Coba lagi.',
    );
  }

  Future<List<Note>> list({int? gardenPlantId}) async {
  // Mempertahankan filter tanaman dari Kebun Saya
  // dan mencegah browser menggunakan cache lama.
  final url = _uri().replace(
    queryParameters: {
      if (gardenPlantId != null)
        'garden_plant': '$gardenPlantId',
      '_refresh': DateTime.now().microsecondsSinceEpoch.toString(),
    },
  );

  final response = await sessionHttp
      .get(url, headers: await _headers())
      .timeout(const Duration(seconds: 20));

  final data = _decode(response);

  final rows = data is List
      ? data
      : (data is Map ? data['results'] : null);

  if (rows is! List) {
    throw const NotesException(
      'Format daftar catatan tidak sesuai.',
    );
  }

  return rows
      .map(
        (e) => Note.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
      .toList();
}

  Future<Note> detail(int id) async {
    final response = await sessionHttp
        .get(_uri('$id/'), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    return Note.fromJson(Map<String, dynamic>.from(_decode(response) as Map));
  }

  Future<Note> save(Note note, {required bool editing, XFile? photo}) async {
    final url = editing ? _uri('${note.id}/') : _uri();
    final headers = await _headers(write: true);
    final request = http.MultipartRequest(editing ? 'PATCH' : 'POST', url)
      ..headers.addAll(headers)
      ..fields.addAll(note.toJson());
    if (photo != null) {
      final bytes = await photo.readAsBytes();
      final png = photo.name.toLowerCase().endsWith('.png');
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: photo.name,
          contentType: MediaType('image', png ? 'png' : 'jpeg'),
        ),
      );
    }
    final response = await sessionHttp
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 30));
    return Note.fromJson(Map<String, dynamic>.from(_decode(response) as Map));
  }

  Future<void> delete(int id) async {
    final response = await sessionHttp
        .delete(_uri('$id/'), headers: await _headers(write: true))
        .timeout(const Duration(seconds: 20));
    _decode(response);
  }

  String? imageUrl(String? image) {
    if (image == null || image.isEmpty) return null;
    final uri = _uri().resolve(image);
    return (uri.scheme == 'http' || uri.scheme == 'https')
        ? uri.toString()
        : null;
  }
}
