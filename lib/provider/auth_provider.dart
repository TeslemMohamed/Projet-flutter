import 'package:flutter/material.dart';
import 'package:projet_flutter/model/user_model.dart';
import 'package:projet_flutter/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  // ===== Getters =====
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ===== Register =====
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      UserModel? registeredUser = await _authService.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
      );

      if (registeredUser != null) {
        _user = registeredUser;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = "Échec de l'inscription";
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ===== Login =====
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      UserModel? loggedUser = await _authService.login(
        email: email,
        password: password,
      );

      if (loggedUser != null) {
        _user = loggedUser;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = "Email ou mot de passe incorrect";
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ===== Logout =====
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  // ===== Check if logged =====
  bool get isAuthenticated => _user != null;
    // ===== Forgot Password =====
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = "Impossible d'envoyer l'email de réinitialisation";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

}
