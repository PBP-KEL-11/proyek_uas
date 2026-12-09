import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:proyek_uas/authentication/services/session_http.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:proyek_uas/config.dart';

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
      _uri('api/dashboard/'),
      headers: const {'Accept':'application/json'}
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((item) => Greentrack.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Greentrack> greentrackDetails(String userID) async {
    final response = await sessionHttp.get(
      _uri('$userID/'),
      headers: const {'Accept':'application/json'}
      );
      return Greentrack.fromJson(Map<String, dynamic>.from(jsonDecode(response.body) as Map));
  }

  Future<Greentrack> createGreentrack(Greentrack greentrack) async {
    final response = await _client.post(
      _uri('api/dashboard/'),
      headers: const {'Accept':'application/json'},
      body: jsonEncode(greentrack.toJson()),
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