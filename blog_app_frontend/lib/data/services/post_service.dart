import 'package:dio/dio.dart';

import '../models/post_models.dart';

class PostService {
  PostService(this._dio);

  final Dio _dio;

  Future<PostItem> createPost({
    required String title,
    required String content,
  }) async {
    final response = await _dio.post(
      '/post/create',
      data: {'title': title, 'content': content},
    );

    return PostItem.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PaginatedPostsResponse> getPosts({
    required int page,
    required int pageSize,
  }) async {
    final response = await _dio.get(
      '/post/get_post',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    return PaginatedPostsResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<ToggleLikeResponse> toggleLike(int postId) async {
    final response = await _dio.post('/post/$postId/toggle_like');

    return ToggleLikeResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
