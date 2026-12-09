import 'package:flutter/foundation.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/profile/models/user.dart';
import 'package:image_picker/image_picker.dart';

/// Holds the logged-in user for the current session.
/// The session cookie itself lives inside [ApiClient].
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient);

  final ApiClient _apiClient;
  User? _user;

  /// User yang sedang login, atau null kalau belum login.
  User? get user => _user;
  bool get isLoggedIn => _user != null;

  User _parseUser(Map<String, dynamic> data) =>
      User.fromJson(Map<String, dynamic>.from(data['user'] as Map));

  Future<void> login(String username, String password) async {
    final data = await _apiClient.login(username, password);
    _user = _parseUser(data);
    notifyListeners();
  }

  Future<void> logout() async {
    if (_user == null) return;
    try {
      await _apiClient.logout();
    } on ApiException catch (e) {
      if (e.statusCode != 401 && e.statusCode != 403) rethrow;
    }
    _user = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await _apiClient.deleteAccount();
    _user = null;
    notifyListeners();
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
    _user = _parseUser(data);
    notifyListeners();
  }

  Future<void> forgotPassword(String email) async {
    await _apiClient.forgotPassword(email);
  }

  /// Perbarui profil lewat PATCH /api/auth/me/ lalu simpan hasilnya.
  Future<void> updateProfile({
  required String username,
  required String email,
  required String firstName,
  required String lastName,
  XFile? photo,
   bool removePhoto = false,
  }) async {
    final data = await _apiClient.updateProfile(
      {
        'username': username,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
      },
      photo: photo,
      removePhoto: removePhoto,
    );
    _user = _parseUser(data);
    notifyListeners();
  }
}
