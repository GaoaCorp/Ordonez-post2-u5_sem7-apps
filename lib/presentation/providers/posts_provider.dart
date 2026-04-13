// lib/presentation/providers/posts_provider.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/remote/network/dio_client.dart';
import '../../data/remote/service/post_service.dart';
import '../../data/remote/dto/post_dto.dart';
import '../../domain/model/post.dart';

final dioProvider = Provider((_) => buildDioClient());
final postServiceProvider =
    Provider((ref) => PostService(ref.watch(dioProvider)));

class PostsNotifier extends AsyncNotifier<List<Post>> {
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  Future<List<Post>> build() => _fetchPage(1);

  Future<List<Post>> _fetchPage(int page) async {
    final service = ref.read(postServiceProvider);
    try {
      final dtos = await service.fetchPosts(page: page, limit: 15);
      _hasMore = dtos.length == 15;
      return dtos.map((d) => d.toDomain()).toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> fetchNextPage() async {
    if (!_hasMore || _isLoadingMore) return;
    if (state is! AsyncData) return;
    _isLoadingMore = true;
    final current = state.valueOrNull ?? [];
    _page++;
    try {
      final newPosts = await _fetchPage(_page);
      state = AsyncValue.data([...current, ...newPosts]);
    } on AppError catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    _page = 1;
    _hasMore = true;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }
}

final postsProvider = AsyncNotifierProvider<PostsNotifier, List<Post>>(
  PostsNotifier.new,
);
