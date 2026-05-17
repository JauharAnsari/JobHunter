import '../../data/models/auth_models.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(String username, String password);
}
