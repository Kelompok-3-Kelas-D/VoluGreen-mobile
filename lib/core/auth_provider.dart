import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'google_auth.dart';
import 'models.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this.api) {
    api.onUnauthorized = _expire;
  }

  static const _tokenKey = 'token';
  final ApiClient api;
  AppUser? user;
  bool ready = false;
  String? restoreError;
  bool _restoring = false;
  int _profileRequest = 0;

  bool get loggedIn => user != null;

  Future<void> restore() async {
    if (_restoring) return;
    _restoring = true;
    if (ready) {
      ready = false;
      restoreError = null;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      api.token = prefs.getString(_tokenKey);
      if (api.token != null) await refreshProfile();
    } on ApiException catch (error) {
      if (!error.unauthorized) restoreError = error.message;
    } on Exception {
      restoreError = 'Sesi tersimpan tidak dapat dibuka.';
    } finally {
      _restoring = false;
      ready = true;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    final result = await api.postPublic('auth/login/', {
      'username': username,
      'password': password,
    });
    await _startSession(result);
  }

  /// Masuk dengan Google. Mengembalikan `false` bila pengguna membatalkan.
  Future<bool> loginWithGoogle() async {
    final idToken = await GoogleAuth.idToken();
    if (idToken == null) return false;
    final result = await api.postPublic('auth/google/', {'id_token': idToken});
    await _startSession(result);
    return true;
  }

  /// Membuat akun baru tanpa langsung masuk. Pengguna kembali ke layar masuk
  /// dengan kredensialnya sudah terisi, jadi sesi baru dimulai lewat [login].
  Future<void> register(Map<String, dynamic> body) async {
    await api.postPublic('auth/register/', body);
  }

  Future<void> _startSession(dynamic result) async {
    final token = _readToken(result);
    final profile = _readUser(result['user']);
    final prefs = await SharedPreferences.getInstance();
    api.token = token;
    user = profile;
    await prefs.setString(_tokenKey, token);
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final session = api.sessionRevision;
    final request = ++_profileRequest;
    final result = await api.get('auth/me/');
    _updateUser(result, session, request);
  }

  Future<void> updateProfile(Map<String, dynamic> body) async {
    final session = api.sessionRevision;
    final request = ++_profileRequest;
    final result = await api.patch('auth/me/', body);
    _updateUser(result, session, request);
  }

  void _updateUser(dynamic result, int session, int request) {
    if (session != api.sessionRevision || request != _profileRequest) return;
    user = _readUser(result);
    notifyListeners();
  }

  Future<void> changePassword(
    String old,
    String next,
    String confirmation,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final session = api.sessionRevision;
    final result = await api.post('auth/password/', {
      'old_password': old,
      'new_password1': next,
      'new_password2': confirmation,
    });
    if (session != api.sessionRevision) return;
    final token = _readToken(result);
    api.token = token;
    await prefs.setString(_tokenKey, token);
  }

  Future<void> logout() async {
    final session = api.sessionRevision;
    try {
      if (api.token != null) await api.post('auth/logout/');
    } on ApiException {
      // Keluar dari perangkat ini juga saat server tidak dapat dihubungi.
    }
    if (session == api.sessionRevision) await _expire();
  }

  Future<void> discardRestoredSession() => _expire();

  Future<void> _expire() async {
    await GoogleAuth.signOut();
    api.token = null;
    user = null;
    restoreError = null;
    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.remove(_tokenKey);
    } finally {
      notifyListeners();
    }
  }

  String _readToken(dynamic result) {
    if (result is Map) {
      final token = result['token'];
      if (token is String && token.isNotEmpty) return token;
    }
    throw ApiException('Token sesi tidak diterima dari server.');
  }

  AppUser _readUser(dynamic result) {
    if (result is Map<String, dynamic>) {
      try {
        return AppUser.fromJson(result);
      } on TypeError {
        throw ApiException('Data profil dari server tidak lengkap.');
      }
    }
    throw ApiException('Data profil dari server tidak ditemukan.');
  }
}
