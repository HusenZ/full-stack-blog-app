class CommentItem {
  CommentItem({
    required this.id,
    required this.userId,
    required this.postId,
    required this.content,
  });

  final int id;
  final int userId;
  final int postId;
  final String content;

  factory CommentItem.fromJson(Map<String, dynamic> json) => CommentItem(
    id: (json['id'] as num).toInt(),
    userId: (json['user_id'] as num).toInt(),
    postId: (json['post_id'] as num).toInt(),
    content: json['content'] as String,
  );
}

class PaginatedCommentsResponse {
  PaginatedCommentsResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  final List<CommentItem> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  factory PaginatedCommentsResponse.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? <dynamic>[])
        .map((item) => CommentItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return PaginatedCommentsResponse(
      items: items,
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 10,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
    );
  }
}
