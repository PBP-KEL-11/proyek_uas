import 'dart:convert';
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
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient(this.authApi);

  final auth.ApiClient authApi;
  String get baseUrl =>
      apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  
  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<Greentrack>> getGreentrackList() async {
    final response = await sessionHttp.get(
      _uri('/dashboard/api/v1/dashboard/'),
      headers: const {'Accept':'application/json'}
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((item) => Greentrack.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Greentrack> greentrackDetails(String userID) async {
    final response = await sessionHttp.get(
      _uri('/dashboard/api/v1/dashboard/$userID/'),
      headers: const {'Accept':'application/json'}
      );
      return Greentrack.fromJson(Map<String, dynamic>.from(jsonDecode(response.body) as Map));
  }

  

  Future<void> createGreentrack({required String nickname, required description}) async {
    final body ={
      "greentrack_nickname": nickname,
      "greentrack_description": description,
      "current_xp":0,
      "xp_max":250,
      "level_number":1,
      "current_level": "Novice Gardener",
      "active_badge": "Tidak Ada Badge Aktif",
    };
    
    final response = await sessionHttp.post(
      _uri('dashboard/api/dashboard/'),
      headers: const {'Accept':'application/json'},
      body: body,
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body);
    return decoded.map((item) => Greentrack.fromJson(item as Map<String, dynamic>));
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}