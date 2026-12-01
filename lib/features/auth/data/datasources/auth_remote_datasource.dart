import 'package:hetta/features/auth/data/models/login_response_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  });

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<LoginResponseModel> verifyOtp({
    required String email,
    required String code,
  });

  /// POST /auth/resend-otp with {email}; an empty success response.
  Future<void> resendOtp({required String email});
}
