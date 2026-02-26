import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/favorites_provider.dart';
import '../../news/presentation/widgets/article_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Articles')),
      body: favAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load saved articles.')),
        data: (articles) {
          if (articles.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_outline, size: 64),
                  SizedBox(height: 12),
                  Text('No saved articles yet.',
                      style: TextStyle(fontSize: 16)),
                  SizedBox(height: 6),
                  Text('Tap the bookmark icon on any article to save it.'),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: articles.length,
            itemBuilder: (_, i) {
              final article = articles[i];
              return Dismissible(
                key: ValueKey(article.url),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  color: Colors.red,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) =>
                    ref.read(favoritesProvider.notifier).remove(article.url),
                child: ArticleCard(article: article),
              );
            },
          );
        },
      ),
    );
  }
}
