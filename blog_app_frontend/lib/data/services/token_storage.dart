import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage(this._storage);

  static const _tokenKey = 'auth_token';
  static const _usernameKey = 'username';
  final FlutterSecureStorage _storage;

  Future<void> saveSession({
    required String token,
    required String username,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _usernameKey, value: username);
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<String?> readUsername() => _storage.read(key: _usernameKey);

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _usernameKey);
  }

  Future<int?> readUserIdFromToken() async {
    final token = await readToken();
    if (token == null || token.trim().isEmpty) return null;

    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;

      final userId = map['user_id'] ?? map['id'] ?? map['sub'];
      if (userId is int) return userId;
      if (userId is String) return int.tryParse(userId);
    } catch (_) {
      return null;
    }

    return null;
  }
}
