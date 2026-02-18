class PostItem {
  PostItem({
    required this.id,
    required this.title,
    required this.content,
    required this.userId,
    required this.totalLikes,
    required this.isLiked,
  });

  final int id;
  final String title;
  final String content;
  final int userId;
  final int totalLikes;
  final bool isLiked;

  factory PostItem.fromJson(Map<String, dynamic> json) => PostItem(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String,
    content: json['content'] as String,
    userId: (json['user_id'] as num).toInt(),
    totalLikes: (json['total_likes'] as num).toInt(),
    isLiked: json['is_liked'] as bool? ?? false,
  );

  PostItem copyWith({int? totalLikes, bool? isLiked}) {
    return PostItem(
      id: id,
      title: title,
      content: content,
      userId: userId,
      totalLikes: totalLikes ?? this.totalLikes,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

class PaginatedPostsResponse {
  PaginatedPostsResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  final List<PostItem> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  factory PaginatedPostsResponse.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? <dynamic>[])
        .map((item) => PostItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return PaginatedPostsResponse(
      items: items,
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 10,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
    );
  }
}

class ToggleLikeResponse {
  ToggleLikeResponse({required this.liked});

  final bool liked;

  factory ToggleLikeResponse.fromJson(Map<String, dynamic> json) =>
      ToggleLikeResponse(liked: json['liked'] as bool? ?? false);
}
