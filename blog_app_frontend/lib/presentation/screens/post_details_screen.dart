import 'package:flutter/material.dart';

import '../../core/api_error.dart';
import '../../data/models/comment_models.dart';
import '../../data/models/post_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/comment_repository.dart';
import '../widgets/empty_state.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({
    required this.post,
    required this.commentRepository,
    required this.authRepository,
    super.key,
  });

  final PostItem post;
  final CommentRepository commentRepository;
  final AuthRepository authRepository;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _commentController = TextEditingController();

  final List<CommentItem> _comments = [];
  final int _pageSize = 10;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmittingComment = false;
  String? _error;
  int? _userId;

  bool get _hasMore => _currentPage < _totalPages;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    _userId = await widget.authRepository.readUserId();
    await _loadComments(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      if (!_isLoadingMore && !_isLoading && _hasMore) {
        _loadComments();
      }
    }
  }

  Future<void> _loadComments({bool reset = false}) async {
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
      final response = await widget.commentRepository.fetchComments(
        postId: widget.post.id,
        page: _currentPage,
        pageSize: _pageSize,
      );

      setState(() {
        if (reset) _comments.clear();
        _comments.addAll(response.items);
        _totalPages = response.totalPages;
        if (_currentPage < _totalPages) _currentPage++;
      });
    } catch (e) {
      setState(
        () => _error = extractApiError(e, fallback: 'Failed to load comments'),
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

  Future<void> _addComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to resolve your user id from token. Please login again.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmittingComment = true);

    try {
      final comment = await widget.commentRepository.addComment(
        userId: _userId!,
        postId: widget.post.id,
        content: content,
      );

      setState(() {
        _comments.insert(0, comment);
        _commentController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(extractApiError(e, fallback: 'Could not add comment')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Details')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(widget.post.content),
                    const SizedBox(height: 10),
                    Text(
                      'Likes: ${widget.post.totalLikes}',
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadComments(reset: true),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? ListView(
                      children: [
                        const SizedBox(height: 80),
                        EmptyState(
                          title: 'Could not load comments',
                          subtitle: _error!,
                        ),
                      ],
                    )
                  : _comments.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 80),
                        EmptyState(
                          title: 'No comments yet',
                          subtitle:
                              'Be the first one to join the conversation.',
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _comments.length + (_isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _comments.length) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final comment = _comments[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(comment.content),
                                const SizedBox(height: 8),
                                Text(
                                  'User #${comment.userId}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _isSubmittingComment ? null : _addComment,
                    child: _isSubmittingComment
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
