import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/news_provider.dart';
import 'widgets/article_card.dart';

class ArticleListScreen extends ConsumerWidget {
  const ArticleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsProvider);
    final isGrid = ref.watch(isGridViewProvider);
    final subcategory = ref.watch(selectedSubcategoryProvider);

    return Column(
      children: [
        // Subcategory chips
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: NewsSubcategory.values.map((sub) {
              final selected = sub == subcategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(sub.label),
                  selected: selected,
                  onSelected: (_) => ref
                      .read(selectedSubcategoryProvider.notifier)
                      .state = sub,
                ),
              );
            }).toList(),
          ),
        ),

        // Grid/List toggle
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Icon(isGrid ? Icons.list : Icons.grid_view),
              onPressed: () =>
                  ref.read(isGridViewProvider.notifier).state = !isGrid,
            ),
          ),
        ),

        // Article list / grid
        Expanded(
          child: newsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 48),
                  const SizedBox(height: 8),
                  Text('Failed to load news',
                      style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text('Check your connection and try again.',
                      style: Theme.of(context).textTheme.bodySmall),
                  TextButton(
                    onPressed: () =>
                        ref.read(newsProvider.notifier).refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (articles) {
              if (articles.isEmpty) {
                return const Center(child: Text('No articles found.'));
              }
              if (isGrid) {
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(newsProvider.notifier).refresh(),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: articles.length,
                    itemBuilder: (_, i) => ArticleCard(
                      article: articles[i],
                      isGrid: true,
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(newsProvider.notifier).refresh(),
                child: ListView.builder(
                  itemCount: articles.length,
                  itemBuilder: (_, i) =>
                      ArticleCard(article: articles[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
