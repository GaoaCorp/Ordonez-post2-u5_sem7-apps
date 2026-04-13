// lib/domain/model/post.dart
class Post {
  final int id;
  final int userId;
  final String title;
  final String excerpt;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.excerpt,
  });
}
