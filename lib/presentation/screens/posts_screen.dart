// lib/presentation/screens/posts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/remote/service/post_service.dart';
import '../providers/posts_provider.dart';

class PostsScreen extends ConsumerStatefulWidget {
  const PostsScreen({super.key});

  @override
  ConsumerState<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends ConsumerState<PostsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(postsProvider.notifier).fetchNextPage();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Posts — Unidad 5"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 64, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  _errorMessage(err),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  onPressed: () =>
                      ref.read(postsProvider.notifier).refresh(),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        data: (posts) => posts.isEmpty
            ? const Center(child: Text('No hay posts disponibles.'))
            : RefreshIndicator(
                onRefresh: () => ref.read(postsProvider.notifier).refresh(),
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: posts.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: CircleAvatar(child: Text("${posts[i].userId}")),
                    title: Text(
                      posts[i].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      posts[i].excerpt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  String _errorMessage(Object err) => switch (err) {
        NetworkError() => 'Sin conexión a internet.',
        UnauthorizedError() => 'No autorizado.',
        NotFoundError() => 'Recurso no encontrado.',
        ServerError(code: final c) => 'Error del servidor ($c).',
        _ => 'Error inesperado.',
      };
}
