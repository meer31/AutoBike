import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseService _supabaseService = SupabaseService();

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    return await _supabaseService.signUp(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _supabaseService.signIn(email: email, password: password);
  }

  Future<void> logout() async {
    await _supabaseService.signOut();
  }

  User? get currentUser => _supabaseService.currentUser;

  Stream<AuthState> get authStateChanges => _supabaseService.authStateChanges;

  bool get isLoggedIn => _supabaseService.currentUser != null;
}
