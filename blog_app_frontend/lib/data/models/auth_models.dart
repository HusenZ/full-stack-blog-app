class RegisterRequest {
  RegisterRequest({
    required this.name,
    required this.username,
    required this.password,
    required this.email,
  });

  final String name;
  final String username;
  final String password;
  final String email;

  Map<String, dynamic> toJson() => {
    'name': name,
    'username': username,
    'password': password,
    'email': email,
  };
}

class UserResponse {
  UserResponse({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
  });

  final int id;
  final String name;
  final String username;
  final String email;

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
  );
}

class LoginRequest {
  LoginRequest({required this.username, required this.password});

  final String username;
  final String password;

  Map<String, dynamic> toJson() => {'username': username, 'password': password};
}

class LoginResponse {
  LoginResponse({required this.token, required this.username});

  final String token;
  final String username;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    token: json['token'] as String,
    username: json['username'] as String,
  );
}
