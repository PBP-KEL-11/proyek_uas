import 'package:flutter/foundation.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';

/// Menyimpan siapa yang sedang login. Layar cukup memanggil login() atau
/// logout(), dan widget yang memantau AuthState otomatis ikut diperbarui.
class AuthState extends ChangeNotifier {
  AuthState(this._api);

  final ApiClient _api;

  Map<String, dynamic>? _user;

  /// Data user dari server (id, username, email, first_name, ...), atau null.
  Map<String, dynamic>? get user => _user;

  bool get isLoggedIn => _user != null;

  Future<void> login(String username, String password) async {
    final data = await _api.login(username, password);
    _user = Map<String, dynamic>.from(data['user']);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } finally {
      // Walaupun request gagal, status di aplikasi tetap dibersihkan.
      _user = null;
      notifyListeners();
    }
  }
}
