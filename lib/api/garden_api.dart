import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../authentication/services/session_http.dart';
import '../config.dart';
import '../models/garden_plant.dart';

class GardenException implements Exception {
  final String message;
  const GardenException(this.message);

  @override
  String toString() => message;
}

/// Ringkasan kebun untuk header layar Kebun.
class GardenSummary {
  final int plants;
  final int needsWater;
  final int journals;

  const GardenSummary({
    required this.plants,
    required this.needsWater,
    required this.journals,
  });

  factory GardenSummary.fromJson(Map<String, dynamic> json) => GardenSummary(
        plants: (json['plants'] as num?)?.toInt() ?? 0,
        needsWater: (json['needs_water'] as num?)?.toInt() ?? 0,
        journals: (json['journals'] as num?)?.toInt() ?? 0,
      );
}

/// Endpoint kebun (`/api/plants/garden/`) yang membutuhkan sesi login.
class GardenApi {
  final CookieRequest session;

  GardenApi(this.session);

  Uri _uri([String suffix = '']) => Uri.parse(
        '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/plants/garden/$suffix',
      );

  Uri _csrfUri() => Uri.parse(
        '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/auth/csrf/',
      );

  Future<Map<String, String>> _headers({bool write = false}) async {
    if (kIsWeb) {
      final headers = <String, String>{'Accept': 'application/json'};
      if (write) {
        final response = await sessionHttp
            .get(_csrfUri(), headers: headers)
            .timeout(const Duration(seconds: 20));
        final result = _decode(response);
        if (result is! Map || result['csrfToken'] is! String) {
          throw const GardenException(
            'Token CSRF tidak ditemukan. Silakan login ulang.',
          );
        }
        headers['X-CSRFToken'] = result['csrfToken'] as String;
      }
      return headers;
    }

    await session.init();
    if (!session.loggedIn || session.cookies['sessionid'] == null) {
      throw const GardenException('Silakan login terlebih dahulu.');
    }

    String? csrf;
    if (write) {
      final result = await session
          .get(_csrfUri().toString())
          .timeout(const Duration(seconds: 20));
      if (result is! Map || result['csrfToken'] is! String) {
        throw const GardenException('Sesi berakhir. Silakan login ulang.');
      }
      csrf = result['csrfToken'] as String;
    }

    return {
      'Accept': 'application/json',
      'Cookie': session.cookies.entries
          .where((entry) =>
              entry.key == 'sessionid' || entry.key == 'csrftoken')
          .map((entry) => '${entry.key}=${entry.value.value}')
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
      throw GardenException(
        'Server tidak mengirim JSON (${response.statusCode}). Periksa URL API.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const GardenException(
        'Sesi tidak valid atau akses ditolak. Silakan login ulang.',
      );
    }
    if (response.statusCode == 404) {
      throw const GardenException('Tanaman tidak ditemukan di kebunmu.');
    }
    if (response.statusCode == 400 && data is Map) {
      throw GardenException(
        data.entries.map((entry) => '${entry.key}: ${entry.value}').join('\n'),
      );
    }
    throw GardenException(
      'Permintaan gagal (${response.statusCode}). Coba lagi.',
    );
  }

  Future<List<GardenPlant>> list() async {
    final response = await sessionHttp
        .get(_uri(), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    final data = _decode(response);
    final rows = data is List ? data : (data is Map ? data['results'] : null);
    if (rows is! List) {
      throw const GardenException('Format daftar kebun tidak sesuai.');
    }
    return [
      for (final row in rows)
        if (row is Map) GardenPlant.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  Future<GardenSummary> summary() async {
    final response = await sessionHttp
        .get(_uri('summary/'), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    return GardenSummary.fromJson(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  }

  /// Tambah spesies dari katalog ke kebun. Mengembalikan true bila baru.
  Future<bool> addSpecies(int speciesId) async {
    final headers = await _headers(write: true);
    final response = await sessionHttp
        .post(
          _uri('add/'),
          headers: {...headers, 'Content-Type': 'application/json'},
          body: jsonEncode({'species_id': speciesId}),
        )
        .timeout(const Duration(seconds: 30));
    final data = _decode(response);
    return data is Map && data['created'] == true;
  }

  Future<GardenPlant> detail(int id) async {
    final response = await sessionHttp
        .get(_uri('$id/'), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    return GardenPlant.fromJson(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  }

  Future<GardenPlant> water(int id) async {
    final response = await sessionHttp
        .post(_uri('$id/water/'), headers: await _headers(write: true))
        .timeout(const Duration(seconds: 20));
    final data = _decode(response);
    final plant = data is Map ? (data['plant'] ?? data) : data;
    return GardenPlant.fromJson(Map<String, dynamic>.from(plant as Map));
  }

  Future<void> remove(int id) async {
    final response = await sessionHttp
        .delete(_uri('$id/'), headers: await _headers(write: true))
        .timeout(const Duration(seconds: 20));
    _decode(response);
  }
}
