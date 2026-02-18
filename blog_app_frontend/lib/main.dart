import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/comment_repository.dart';
import 'data/repositories/post_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_service.dart';
import 'data/services/comment_service.dart';
import 'data/services/post_service.dart';
import 'data/services/token_storage.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/post_feed_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const secureStorage = FlutterSecureStorage();
  final tokenStorage = TokenStorage(secureStorage);
  final apiClient = ApiClient(tokenStorage: tokenStorage);

  final authRepository = AuthRepository(
    service: AuthService(apiClient.dio),
    tokenStorage: tokenStorage,
  );

  final postRepository = PostRepository(PostService(apiClient.dio));
  final commentRepository = CommentRepository(CommentService(apiClient.dio));

  runApp(
    BlogApp(
      authRepository: authRepository,
      postRepository: postRepository,
      commentRepository: commentRepository,
    ),
  );
}

class BlogApp extends StatefulWidget {
  const BlogApp({
    required this.authRepository,
    required this.postRepository,
    required this.commentRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final PostRepository postRepository;
  final CommentRepository commentRepository;

  @override
  State<BlogApp> createState() => _BlogAppState();
}

class _BlogAppState extends State<BlogApp> {
  bool? _isAuthenticated;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final token = await widget.authRepository.readToken();
    if (!mounted) return;
    setState(() => _isAuthenticated = token != null && token.isNotEmpty);
  }

  void _onLoginSuccess() {
    setState(() => _isAuthenticated = true);
  }

  void _onLogout() {
    setState(() => _isAuthenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blogs app',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardTheme: CardThemeData(
          elevation: 0.8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          surfaceTintColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: _isAuthenticated == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _isAuthenticated!
          ? PostFeedScreen(
              postRepository: widget.postRepository,
              commentRepository: widget.commentRepository,
              authRepository: widget.authRepository,
              onLogout: _onLogout,
            )
          : LoginScreen(
              authRepository: widget.authRepository,
              onLoginSuccess: _onLoginSuccess,
            ),
    );
  }
}
