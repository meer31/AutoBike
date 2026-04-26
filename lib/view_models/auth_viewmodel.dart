import 'package:flutter/material.dart';
import 'package:showroom_sales_app/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/auth_service.dart';
import 'base_viewmodel.dart';

class AuthViewModel extends BaseViewModel {
  final AuthService _authService = AuthService();

  User? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    await runBusyFuture(
      _authService.register(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      ),
      successMessage: AppConstants.registerSuccess,
      errorMessage: 'Registration failed',
    );
  }

  Future<void> login({required String email, required String password}) async {
    setState(ViewState.busy);
    try {
      await _authService.login(email: email, password: password);
      setSuccess(AppConstants.loginSuccess);
    } on AuthException catch (e) {
      // Surface the exact Supabase error message so the user knows what went wrong.
      // Common messages: "Email not confirmed", "Invalid login credentials", etc.
      setError(e.message);
      rethrow;
    } catch (e) {
      setError(e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    await runBusyFuture(
      _authService.logout(),
      successMessage: 'Logged out successfully',
      errorMessage: 'Logout failed',
    );
  }

  Stream<AuthState> get authStateChanges => _authService.authStateChanges;
}
