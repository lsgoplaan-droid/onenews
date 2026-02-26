import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/theme_provider.dart';
import '../providers/news_provider.dart';
import 'article_list_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return DefaultTabController(
      length: NewsCategory.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'OneNews',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => context.push('/search'),
            ),
            IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => ref.read(themeProvider.notifier).toggle(),
            ),
            IconButton(
              icon: const Icon(Icons.bookmark_outlined),
              onPressed: () => context.push('/favorites'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: NewsCategory.values
                .map((c) => Tab(text: c.label))
                .toList(),
            onTap: (index) {
              ref.read(selectedCategoryProvider.notifier).state =
                  NewsCategory.values[index];
              ref.read(selectedSubcategoryProvider.notifier).state =
                  NewsSubcategory.all;
            },
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: NewsCategory.values
              .map((_) => const ArticleListScreen())
              .toList(),
        ),
      ),
    );
  }
}
