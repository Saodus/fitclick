import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fitclick/models/user_model.dart';

/// This class handles authentication-related operations using Supabase.
/// It provides methods for signing up, signing in, signing out,
/// checking authentication status, and updating user information.
class AuthController {
  final SupabaseClient supabase;

  AuthController({required this.supabase});

  Future<UserModel?> getCurrentUser() async {
    final session = supabase.auth.currentSession;
    if (session != null) {
      return UserModel.fromSession(session);
    }
    return null;
  }

  Future<bool> isAuthenticated() async {
    final session = supabase.auth.currentSession;
    return session != null;
  }

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  Future<void> updatePassword (String newPassword, String confirmPassword) async {
    final user = supabase.auth.currentUser;
    if (user != null && newPassword == confirmPassword) {
      await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } else {
      throw Exception("Passwords do not match or user is not authenticated.");
    }
  }

  Future<void> updateEmail(String newEmail) async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      await supabase.auth.updateUser(
        UserAttributes(email: newEmail),
      );
    } else {
      throw Exception("User is not authenticated.");
    }
  }

  Stream<AuthState> get onAuthStateChange => supabase.auth.onAuthStateChange;
}