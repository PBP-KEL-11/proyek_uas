import 'package:flutter/foundation.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';

/// Holds the logged-in user for the current session.
/// The session cookie itself lives inside [ApiClient].
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient);

  final ApiClient _apiClient;
  Map<String, dynamic>? _user;

  /// User data from the server (id, username, email, first_name, ...).
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<void> login(String username, String password) async {
    final data = await _apiClient.login(username, password);
    _user = Map<String, dynamic>.from(data['user'] as Map);
    notifyListeners();
  }

  Future<void> logout() async {
    if (_user == null) return;

    try {
      await _apiClient.logout();
    } on ApiException catch (e) {
      debugPrint('Logout failed: ${e.message}');
    } finally {
      // Always clear local state, even if the server request fails.
      _user = null;
      notifyListeners();
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String fullName,
    required String password1,
    required String password2,
  }) async {
    final data = await _apiClient.register(
      username: username,
      email: email,
      fullName: fullName,
      password1: password1,
      password2: password2,
    );
    _user = Map<String, dynamic>.from(data['user'] as Map);
    notifyListeners();
  }
}
