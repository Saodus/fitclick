import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:fitclick/models/user_model.dart';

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

  Stream<AuthState> get onAuthStateChange => supabase.auth.onAuthStateChange;
}