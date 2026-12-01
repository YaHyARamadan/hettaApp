import 'package:hetta/features/auth/data/models/user_model.dart';

final class LoginResponseModel {
  const LoginResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserModel user;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final Object? rawUser = json['user'];
    if (rawUser is! Map) {
      throw const FormatException('Login response has no user object.');
    }

    return LoginResponseModel(
      accessToken: '${json['accessToken'] ?? ''}',
      refreshToken: '${json['refreshToken'] ?? ''}',
      user: UserModel.fromJson(Map<String, dynamic>.from(rawUser)),
    );
  }
}
