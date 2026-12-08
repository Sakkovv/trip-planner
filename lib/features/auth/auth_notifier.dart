import 'package:flutter/foundation.dart';
import '../../core/storage/secure_store.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._secureStore, {String? initialToken})
    : _token = initialToken;

  final SecureStore _secureStore;
  String? _token;
  bool _isLoading = false;
  String? _error;

  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (password.trim().length < 4) {
        _error = 'Пароль должен содержать минимум 4 символа';
        return false;
      }
      final fakeJwt =
          'token_${email.trim()}_${DateTime.now().millisecondsSinceEpoch}';
      await _secureStore.writeToken(fakeJwt);
      _token = fakeJwt;
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _secureStore.deleteToken();
    _token = null;
    notifyListeners();
  }
}
