import 'package:flutter/foundation.dart';
import 'package:xpense/repository/auth_repository.dart';
import 'package:xpense/services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  // Wire up repository and service
  final AuthRepository _repo = AuthRepository(AuthService());

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? errorMessage;
  String? successMessage;

  // ─── Sign Up ────────────────────────────────────────────────────
  Future<bool> signUp({
    required String userName,
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    final result = await _repo.signUp(
      uName: userName,
      uEmail: email,
      uPassword: password,
    );

    _setLoading(false);

    if (result.isFailure) {
      errorMessage = result.error;
      notifyListeners();
      return false;
    }

    successMessage = result.data;
    notifyListeners();
    return true;
  }

  // ─── Sign In ────────────────────────────────────────────────────
  Future<bool> signIn({required String email, required String password}) async {
    _setLoading(true);

    final result = await _repo.signIn(uEmail: email, uPassword: password);

    _setLoading(false);

    if (result.isFailure) {
      errorMessage = result.error;
      notifyListeners();
      return false;
    }

    notifyListeners();
    return true;
  }

  // ─── Forgot Password ────────────────────────────────────────────
  Future<bool> forgotPassword({required String email}) async {
    _setLoading(true);

    final result = await _repo.forgotPassword(uEmail: email);

    _setLoading(false);

    if (result.isFailure) {
      errorMessage = result.error;
      notifyListeners();
      return false;
    }

    successMessage = result.data;
    notifyListeners();
    return true;
  }

  // ─── Helper ─────────────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }
}
