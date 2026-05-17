import 'package:dio/dio.dart';
import '../../data/datasources/auth_api_service.dart';
import '../../data/models/auth_models.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;

  AuthRepositoryImpl(this._apiService);

  @override
  Future<AuthResponse> login(String username, String password) async {
    try {
      return await _apiService.login(LoginRequest(username: username, password: password));
    } on DioException catch (e) {
      // 5. ERROR LOGGING
      print("❌ LOGIN ERROR [${e.response?.statusCode}]: ${e.response?.data}");
      rethrow;
    } catch (e) {
      print("❌ UNEXPECTED LOGIN ERROR: $e");
      rethrow;
    }
  }
}
