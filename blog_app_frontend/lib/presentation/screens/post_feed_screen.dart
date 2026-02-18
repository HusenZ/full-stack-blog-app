import 'package:flutter/material.dart';

import '../../core/api_error.dart';
import '../../data/models/post_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/comment_repository.dart';
import '../../data/repositories/post_repository.dart';
import '../widgets/empty_state.dart';
import 'create_post_screen.dart';
import 'post_details_screen.dart';

class PostFeedScreen extends StatefulWidget {
  const PostFeedScreen({
    required this.postRepository,
    required this.commentRepository,
    required this.authRepository,
    required this.onLogout,
    super.key,
  });

  final PostRepository postRepository;
  final CommentRepository commentRepository;
  final AuthRepository authRepository;
  final VoidCallback onLogout;

  @override
  State<PostFeedScreen> createState() => _PostFeedScreenState();
}

class _PostFeedScreenState extends State<PostFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<PostItem> _posts = [];

  final int _pageSize = 10;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  String _username = '';

  bool get _hasMore => _currentPage < _totalPages;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _init();
  }

  Future<void> _init() async {
    _username = (await widget.authRepository.readUsername()) ?? '';
    await _loadPosts(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      if (!_isLoadingMore && !_isLoading && _hasMore) {
        _loadPosts();
      }
    }
  }

  Future<void> _loadPosts({bool reset = false}) async {
    if (_isLoading || _isLoadingMore) return;

    if (reset) {
      setState(() {
        _isLoading = true;
        _error = null;
        _currentPage = 1;
        _totalPages = 1;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    try {
      final response = await widget.postRepository.fetchPosts(
        page: _currentPage,
        pageSize: _pageSize,
      );

      setState(() {
        if (reset) _posts.clear();
        _posts.addAll(response.items);
        _totalPages = response.totalPages;
        if (_currentPage < _totalPages) _currentPage++;
      });
    } catch (e) {
      setState(
        () => _error = extractApiError(e, fallback: 'Failed to load posts'),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _toggleLike(PostItem post, int index) async {
    final wasLiked = post.isLiked;
    final optimisticLikes = wasLiked
        ? post.totalLikes - 1
        : post.totalLikes + 1;

    setState(() {
      _posts[index] = post.copyWith(
        isLiked: !wasLiked,
        totalLikes: optimisticLikes,
      );
    });

    try {
      final result = await widget.postRepository.toggleLike(post.id);
      final adjustedLikes = result.liked
          ? post.totalLikes + 1
          : post.totalLikes - 1;

      if (!mounted) return;
      setState(() {
        _posts[index] = post.copyWith(
          isLiked: result.liked,
          totalLikes: adjustedLikes,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _posts[index] = post);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(extractApiError(e, fallback: 'Could not toggle like')),
        ),
      );
    }
  }

  Future<void> _openCreatePost() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreatePostScreen(postRepository: widget.postRepository),
      ),
    );

    if (created == true) {
      await _loadPosts(reset: true);
    }
  }

  Future<void> _logout() async {
    await widget.authRepository.logout();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog Feed'),
        actions: [
          IconButton(
            tooltip: 'Create post',
            onPressed: _openCreatePost,
            icon: const Icon(Icons.add_box_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_username.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              color: const Color(0xFFE0ECFF),
              child: Text(
                'Signed in as $_username',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadPosts(reset: true),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? ListView(
                      children: [
                        const SizedBox(height: 80),
                        EmptyState(
                          title: 'Could not load posts',
                          subtitle: _error!,
                        ),
                      ],
                    )
                  : _posts.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 80),
                        EmptyState(
                          title: 'No posts yet',
                          subtitle: 'Create your first post to start the feed.',
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
                      itemCount: _posts.length + (_isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _posts.length) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final post = _posts[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PostDetailsScreen(
                                    post: post,
                                    commentRepository: widget.commentRepository,
                                    authRepository: widget.authRepository,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    post.content,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            _toggleLike(post, index),
                                        icon: Icon(
                                          post.isLiked
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: post.isLiked
                                              ? Colors.redAccent
                                              : null,
                                        ),
                                      ),
                                      Text('${post.totalLikes} likes'),
                                      const Spacer(),
                                      const Icon(
                                        Icons.chat_bubble_outline,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      const Text('Comments'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.edit_note),
        label: const Text('New Post'),
      ),
    );
  }
}
