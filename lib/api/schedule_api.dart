
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../config.dart';
import '../models/schedule.dart';
import '../authentication/services/api_client.dart' as auth;
import '../authentication/services/session_http.dart';

class ScheduleApi {
  ScheduleApi(this._authApi);

  final auth.ApiClient _authApi;

  String get _baseUrl =>
      apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  String _url(String path) => '$_baseUrl/api/schedules/$path';

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse(_url(path)).replace(
      queryParameters: queryParameters,
    );

    dynamic data;

    if (kIsWeb) {
      final response = await sessionHttp
          .get(
            uri,
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Gagal mengambil data (HTTP ${response.statusCode}).',
        );
      }

      data = jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      data = await _authApi.cookieRequest.get(uri.toString());
    }

    if (data is! Map) {
      throw const FormatException(
        'Format respons API tidak valid.',
      );
    }

    return Map<String, dynamic>.from(data);
  }

  // GET /api/schedules/today/
  Future<TodaySchedule> getToday() async {
    final data = await _getJson('today/');
    return TodaySchedule.fromJson(data);
  }

  // GET /api/schedules/logs/?offset=...
  Future<Map<String, dynamic>> getCareLogs({
    required int offset,
  }) {
    return _getJson(
      'logs/',
      queryParameters: {
        'offset': '$offset',
      },
    );
  }

  // POST /api/schedules/tasks/<id>/complete/
  Future<Map<String, dynamic>> completeTask(int taskId) async {
    final url = _url('tasks/$taskId/complete/');
    dynamic data;

    if (kIsWeb) {
      final response = await sessionHttp
          .post(
            Uri.parse(url),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: '{}',
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Gagal menyelesaikan tugas (HTTP ${response.statusCode}).',
        );
      }

      data = jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      data = await _authApi.cookieRequest.post(url, {});
    }

    if (data is! Map) {
      throw const FormatException(
        'Format respons API tidak valid.',
      );
    }

    return Map<String, dynamic>.from(data);
  }
}
