import 'package:flutter/foundation.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/profile/models/user.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';


/// Holds the logged-in user for the current session.
/// The session cookie itself lives inside [ApiClient].
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient);

  static const _cacheKey = 'cached_user';
  bool _initialized = false;
  bool get initialized => _initialized;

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
    await _cacheUser(Map<String, dynamic>.from(data['user'] as Map));
    notifyListeners();
  }

  Future<void> _cacheUser(Map<String, dynamic> data) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_cacheKey, jsonEncode(data));
}

Future<User?> _loadCachedUser() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_cacheKey);
  if (raw == null) return null;
  try {
    return User.fromJson(jsonDecode(raw));
  } catch (_) {
    return null;
  }
}

  Future<void> _clearCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
  }

  Future<void> tryRestoreSession() async {
    try {
      final data = await _apiClient.me();
      _user = User.fromJson(data);
      await _cacheUser(data); // simpan buat fallback offline nanti
    } on ApiException {
      // Server tegas nolak (401/403) -> sesi memang sudah tidak valid
      _user = null;
      await _clearCachedUser();
    } catch (_) {
      // Gak bisa connect ke server (offline) -> jangan paksa logout,
      // pakai data user terakhir yang kesimpen
      _user = await _loadCachedUser();
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_user == null) return;
    try {
      await _apiClient.logout();
    } on ApiException catch (e) {
      if (e.statusCode != 401 && e.statusCode != 403) rethrow;
    }
    _user = null;
    await _clearCachedUser();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await _apiClient.deleteAccount();
    _user = null;
    await _clearCachedUser();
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
    await _cacheUser(Map<String, dynamic>.from(data['user'] as Map));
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
    await _cacheUser(Map<String, dynamic>.from(data['user'] as Map));
    notifyListeners();
  }
}
