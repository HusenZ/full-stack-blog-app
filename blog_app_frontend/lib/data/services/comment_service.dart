import 'package:dio/dio.dart';

import '../models/comment_models.dart';

class CommentService {
  CommentService(this._dio);

  final Dio _dio;

  Future<PaginatedCommentsResponse> getComments({
    required int postId,
    required int page,
    required int pageSize,
  }) async {
    final response = await _dio.get(
      '/comment/$postId',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    return PaginatedCommentsResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<CommentItem> addComment({
    required int userId,
    required int postId,
    required String content,
  }) async {
    final response = await _dio.post(
      '/comment/add',
      data: {'id': 0, 'user_id': userId, 'post_id': postId, 'content': content},
    );

    return CommentItem.fromJson(response.data as Map<String, dynamic>);
  }
}
