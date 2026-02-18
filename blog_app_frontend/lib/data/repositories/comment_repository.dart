import '../models/comment_models.dart';
import '../services/comment_service.dart';

class CommentRepository {
  CommentRepository(this._service);

  final CommentService _service;

  Future<PaginatedCommentsResponse> fetchComments({
    required int postId,
    required int page,
    required int pageSize,
  }) {
    return _service.getComments(postId: postId, page: page, pageSize: pageSize);
  }

  Future<CommentItem> addComment({
    required int userId,
    required int postId,
    required String content,
  }) {
    return _service.addComment(
      userId: userId,
      postId: postId,
      content: content,
    );
  }
}
