import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:proyek_uas/authentication/services/session_http.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:proyek_uas/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
  : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<Greentrack>> getGreentrack() async {
    final response = await _client.get(
      _uri('api/v1/dashboard/'),
      headers: const {'Accept':'application/json'}
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((item) => Greentrack.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Greentrack> greentrackDetails() async {
    final getUserID = await SharedPreferences.getInstance();
    final String? userID = getUserID.getString('user_id'); 
    final response = await sessionHttp.get(
      _uri('api/v1/$userID/'),
      headers: const {'Accept':'application/json'}
      );
      return Greentrack.fromJson(Map<String, dynamic>.from(jsonDecode(response.body) as Map));
  }

  

  Future<Greentrack> createGreentrack({required String nickname, required description}) async {
    final body ={
      "greentrack_nickname": nickname,
      "greentrack_description": description,
      "current_xp":0,
      "xp_max":250,
      "level_number":1,
      "current_level": "Novice Gardener",
      "active_badge": "Tidak Ada Badge Aktif",
    };
    
    final response = await _client.post(
      _uri('api/dashboard/'),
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