import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  /// 🔐 SIGN UP USER + SAVE ROLE
  Future<void> signUp({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('Signup failed. Try again.');
      }

      /// 🚨 IMPORTANT FIX:
      /// Supabase may create user BUT not create session yet
      /// (when email confirmation is enabled)
      final session = _client.auth.currentSession;

      if (session == null) {
        throw Exception(
          'Account created. Please verify email before logging in.',
        );
      }

      /// ✅ Now safe to insert into users table (RLS allows it)
      await _client.from('users').insert({
        'id': user.id,
        'email': email,
        'role': role,
        'created_at': DateTime.now().toIso8601String(),
      });
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred during signup.');
    }
  }

  /// 🔑 LOGIN USER
  Future<void> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Invalid credentials');
      }
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred during login.');
    }
  }

  /// 🌐 SOCIAL LOGIN
  Future<void> signInWithGoogle() async {
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.creadio://login-callback',
    );
  }

  Future<void> signInWithApple() async {
    await _client.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: 'io.supabase.creadio://login-callback',
    );
  }

  /// 🚪 LOGOUT
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// 👤 CURRENT USER
  User? get currentUser => _client.auth.currentUser;
}
