import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:proyek_uas/config.dart';

/// Satu endpoint yang mau dicek.
class EndpointCheck {
  final String name;
  final String path;

  const EndpointCheck(this.name, this.path);
}

/// Hasil pengecekan satu endpoint.
class CheckResult {
  final EndpointCheck endpoint;

  /// Ada respons HTTP dari server (berapa pun status code-nya).
  final bool reachable;

  /// Respons sukses 2xx.
  final bool ok;

  final int? statusCode;
  final Duration latency;
  final String message;

  const CheckResult({
    required this.endpoint,
    required this.reachable,
    required this.ok,
    required this.statusCode,
    required this.latency,
    required this.message,
  });
}

/// Mengecek apakah backend Django bisa dihubungi dan endpoint-nya merespons.
///
/// Ini hanya untuk diagnostik: hasil 401/403 tetap dianggap "server jalan",
/// cuma endpoint-nya butuh login.
class ApiHealthChecker {
  ApiHealthChecker({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration timeout = Duration(seconds: 5);

  static const List<EndpointCheck> defaultEndpoints = [
    EndpointCheck('Katalog Tanaman', '/api/plants/'),
    EndpointCheck('Profil (butuh login)', '/api/auth/me/'),
    EndpointCheck('Catatan (butuh login)', '/api/notes/'),
  ];

  String get baseUrl => apiBaseUrl;

  Future<CheckResult> check(EndpointCheck endpoint) async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .get(Uri.parse('$apiBaseUrl${endpoint.path}'))
          .timeout(timeout);
      stopwatch.stop();

      final code = response.statusCode;
      final ok = code >= 200 && code < 300;
      final reachable = code < 500;

      return CheckResult(
        endpoint: endpoint,
        reachable: reachable,
        ok: ok,
        statusCode: code,
        latency: stopwatch.elapsed,
        message: _messageFor(code),
      );
    } on TimeoutException {
      stopwatch.stop();
      return CheckResult(
        endpoint: endpoint,
        reachable: false,
        ok: false,
        statusCode: null,
        latency: stopwatch.elapsed,
        message: 'Timeout: server tidak merespons dalam ${timeout.inSeconds}s',
      );
    } catch (e) {
      stopwatch.stop();
      return CheckResult(
        endpoint: endpoint,
        reachable: false,
        ok: false,
        statusCode: null,
        latency: stopwatch.elapsed,
        message: 'Tidak bisa konek: $e',
      );
    }
  }

  Future<List<CheckResult>> checkAll([
    List<EndpointCheck> endpoints = defaultEndpoints,
  ]) {
    return Future.wait(endpoints.map(check));
  }

  String _messageFor(int code) {
    if (code >= 200 && code < 300) return 'OK';
    if (code == 401 || code == 403) return 'Server jalan, endpoint butuh login ($code)';
    if (code >= 500) return 'Server error ($code)';
    return 'Server jalan, respons $code';
  }

  void close() => _client.close();
}
