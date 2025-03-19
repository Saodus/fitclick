import 'package:supabase_flutter/supabase_flutter.dart';

class UserModel {
  final String? id;
  final String? email;
  final Session? session;

  UserModel({
    this.id,
    this.email,
    this.session,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
    );
  }

  factory UserModel.fromSession(Session session) {
    return UserModel(
      id: session.user.id,
      email: session.user.email,
      session: session,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
    };
  }
}