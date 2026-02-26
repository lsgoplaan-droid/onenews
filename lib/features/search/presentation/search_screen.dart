import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/search_provider.dart';
import '../../news/presentation/widgets/article_card.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final searchAsync = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search news...',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (v) =>
              ref.read(searchQueryProvider.notifier).state = v,
        ),
        actions: [
          if (query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () =>
                  ref.read(searchQueryProvider.notifier).state = '',
            ),
        ],
      ),
      body: query.trim().isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, size: 64),
                  SizedBox(height: 12),
                  Text('Search for news articles'),
                ],
              ),
            )
          : searchAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Search failed. Please try again.')),
              data: (articles) {
                if (articles.isEmpty) {
                  return Center(
                    child: Text('No results for "$query"'),
                  );
                }
                return ListView.builder(
                  itemCount: articles.length,
                  itemBuilder: (_, i) =>
                      ArticleCard(article: articles[i]),
                );
              },
            ),
    );
  }
}
