import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/models/login_response_model.dart';

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    final Object? data = response.data;
    if (data is! Map) {
      throw const FormatException('Login response is not an object.');
    }
    return LoginResponseModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _apiClient.post<Object?>(
      ApiEndpoints.register,
      data: {'name': name, 'email': email, 'password': password},
    );
  }

  @override
  Future<LoginResponseModel> verifyOtp({
    required String email,
    required String code,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.verifyOtp,
      data: {'email': email, 'code': code},
    );
    final Object? data = response.data;
    if (data is! Map) {
      throw const FormatException('OTP response is not an object.');
    }
    return LoginResponseModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> resendOtp({required String email}) async {
    await _apiClient.post<Object?>(
      ApiEndpoints.resendOtp,
      data: {'email': email},
    );
  }
}
