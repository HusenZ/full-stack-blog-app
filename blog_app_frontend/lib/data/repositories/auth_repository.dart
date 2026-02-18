import '../models/auth_models.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthRepository {
  AuthRepository({
    required AuthService service,
    required TokenStorage tokenStorage,
  }) : _service = service,
       _tokenStorage = tokenStorage;

  final AuthService _service;
  final TokenStorage _tokenStorage;

  Future<UserResponse> register(RegisterRequest request) =>
      _service.register(request);

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _service.login(request);
    await _tokenStorage.saveSession(
      token: response.token,
      username: response.username,
    );
    return response;
  }

  Future<String?> readToken() => _tokenStorage.readToken();

  Future<String?> readUsername() => _tokenStorage.readUsername();

  Future<int?> readUserId() => _tokenStorage.readUserIdFromToken();

  Future<void> logout() => _tokenStorage.clear();
}
