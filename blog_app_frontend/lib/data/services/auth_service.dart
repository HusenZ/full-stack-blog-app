import 'package:dio/dio.dart';

import '../models/auth_models.dart';

class AuthService {
  AuthService(this._dio);

  final Dio _dio;

  Future<UserResponse> register(RegisterRequest request) async {
    final response = await _dio.post(
      '/user/register',
      data: request.toJson(),
      options: Options(extra: {'auth': false}),
    );

    return UserResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _dio.post(
      '/user/login',
      data: request.toJson(),
      options: Options(extra: {'auth': false}),
    );

    return LoginResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
