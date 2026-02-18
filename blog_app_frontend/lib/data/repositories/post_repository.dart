import '../models/post_models.dart';
import '../services/post_service.dart';

class PostRepository {
  PostRepository(this._service);

  final PostService _service;

  Future<PaginatedPostsResponse> fetchPosts({
    required int page,
    required int pageSize,
  }) {
    return _service.getPosts(page: page, pageSize: pageSize);
  }

  Future<PostItem> createPost({
    required String title,
    required String content,
  }) {
    return _service.createPost(title: title, content: content);
  }

  Future<ToggleLikeResponse> toggleLike(int postId) {
    return _service.toggleLike(postId);
  }
}
