import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // Get Supabase client
  final _client = Supabase.instance.client;


  Future<void> signUp({
    required String userName,
    required String email,
    required String password,
  }) async {
    // Step 1: Create auth user in Supabase
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;

    if (user == null) {
      throw Exception("Signup failed. Please try again.");
    }

    // Step 2: Save extra user info in our users table
    await _client.from('users').insert({
      "id": user.id,
      "user_name": userName,
      "email": email,
      "created_at": DateTime.now().toIso8601String(),
    });
  }

  // ─── Sign In ────────────────────────────────────────────────────
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;

    if (user == null) {
      throw Exception("Login failed. Please try again.");
    }

    // Block login if email is not verified
    if (user.emailConfirmedAt == null) {
      await _client.auth.signOut();
      throw Exception("Please verify your email before logging in.");
    }
  }

  // ─── Forgot Password ────────────────────────────────────────────
  // Supabase sends a reset link to the email
  Future<void> forgotPassword({required String email}) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  // ─── Sign Out ───────────────────────────────────────────────────
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ─── Get Current User ───────────────────────────────────────────
  User? getCurrentUser() {
    return _client.auth.currentUser;
  }
}