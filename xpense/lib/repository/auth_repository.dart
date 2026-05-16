import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:xpense/core/result.dart';
import 'package:xpense/services/auth_service.dart';

class AuthRepository {
  final AuthService _service;

  AuthRepository(this._service);

  // ─── Sign Up ────────────────────────────────────────────────────
  Future<Result> signUp({
    required String uName,
    required String uEmail,
    required String uPassword,
  }) async {
    try {
      await _service.signUp(
        userName: uName,
        email: uEmail,
        password: uPassword,
      );
      return Result.success("Verification email sent. Check your inbox.");
    } on AuthException catch (e) {
      // Supabase auth errors
      return Result.failure(_mapSupabaseError(e.message));
    } on TimeoutException {
      return Result.failure("Request timed out. Please try again.");
    } on SocketException {
      return Result.failure("No internet connection.");
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── Sign In ────────────────────────────────────────────────────
  Future<Result> signIn({
    required String uEmail,
    required String uPassword,
  }) async {
    try {
      await _service.signIn(email: uEmail, password: uPassword);
      return Result.success("Login successful.");
    } on AuthException catch (e) {
      return Result.failure(_mapSupabaseError(e.message));
    } on TimeoutException {
      return Result.failure("Request timed out. Please try again.");
    } on SocketException {
      return Result.failure("No internet connection.");
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── Forgot Password ────────────────────────────────────────────
  Future<Result> forgotPassword({required String uEmail}) async {
    try {
      await _service.forgotPassword(email: uEmail);
      return Result.success("Password reset email sent. Check your inbox.");
    } on AuthException catch (e) {
      return Result.failure(_mapSupabaseError(e.message));
    } on SocketException {
      return Result.failure("No internet connection.");
    } catch (e) {
      return Result.failure("Something went wrong. Please try again.");
    }
  }

  // ─── Map Supabase errors to readable messages ───────────────────
  // Unlike Firebase which gives error codes,
  // Supabase gives error messages as strings
  String _mapSupabaseError(String message) {
    final msg = message.toLowerCase();

    if (msg.contains("already registered") || msg.contains("already exists")) {
      return "This email is already registered.";
    }
    if (msg.contains("invalid login credentials") || msg.contains("invalid email or password")) {
      return "Incorrect email or password.";
    }
    if (msg.contains("email not confirmed")) {
      return "Please verify your email before logging in.";
    }
    if (msg.contains("password should be")) {
      return "Password must be at least 6 characters.";
    }
    if (msg.contains("unable to validate email")) {
      return "Please enter a valid email address.";
    }
    if (msg.contains("network") || msg.contains("connection")) {
      return "Check your internet connection.";
    }

    // If none matched, return original message
    return message;
  }
}