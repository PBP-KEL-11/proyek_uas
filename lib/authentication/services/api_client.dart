import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:proyek_uas/config.dart';

/// Error dari server, berisi kode status dan pesan yang bisa ditampilkan.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Satu-satunya pintu ke server Django.
/// Cookie sesi disimpan di dalam [cookieRequest]. Karena itu cukup SATU
/// ApiClient untuk seluruh aplikasi (dibuat sekali di main.dart), dan semua
/// modul yang butuh login harus memakai objek yang sama.
class ApiClient {
  final CookieRequest cookieRequest = CookieRequest();

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await cookieRequest.login(
      '$apiBaseUrl/api/auth/login/',
      {'username': username, 'password': password},
    );

    // Server membalas 200 saat sukses dan 401 saat username/password salah.
    if (!cookieRequest.loggedIn) {
      throw ApiException(
        401,
        response['message'] ?? 'Username atau password salah',
      );
    }
    return Map<String, dynamic>.from(response);
  }

  Future<void> logout() async {
    await cookieRequest.logout('$apiBaseUrl/api/auth/logout/');
  }
}