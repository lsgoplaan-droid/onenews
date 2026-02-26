import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/news_api_service.dart';
import '../data/guardian_api_service.dart';
import '../data/models/article_model.dart';
import '../../../core/constants/app_constants.dart';

final gNewsServiceProvider = Provider((_) => GNewsService());
final guardianServiceProvider = Provider((_) => GuardianApiService());

// Selected category and subcategory
final selectedCategoryProvider =
    StateProvider<NewsCategory>((_) => NewsCategory.world);

final selectedSubcategoryProvider =
    StateProvider<NewsSubcategory>((_) => NewsSubcategory.all);

// List/grid toggle
final isGridViewProvider = StateProvider<bool>((_) => false);

class NewsNotifier extends AsyncNotifier<List<Article>> {
  Timer? _refreshTimer;

  @override
  Future<List<Article>> build() async {
    // Watch category/subcategory so it refetches when they change.
    final category = ref.watch(selectedCategoryProvider);
    final subcategory = ref.watch(selectedSubcategoryProvider);

    // Cancel any existing timer and start a new one.
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(AppConstants.autoRefreshInterval, (_) {
      ref.invalidateSelf();
    });

    ref.onDispose(() => _refreshTimer?.cancel());

    return _fetch(category, subcategory);
  }

  Future<List<Article>> _fetch(
      NewsCategory category, NewsSubcategory subcategory) async {
    final newsApi = ref.read(gNewsServiceProvider);
    final guardian = ref.read(guardianServiceProvider);

    Object? gnewsError;
    Object? guardianError;

    final results = await Future.wait([
      newsApi
          .fetchTopHeadlines(category: category, subcategory: subcategory)
          .catchError((e) {
        gnewsError = e;
        return <Article>[];
      }),
      guardian
          .fetchArticles(category: category, subcategory: subcategory)
          .catchError((e) {
        guardianError = e;
        return <Article>[];
      }),
    ]);

    // If both APIs failed, surface the error.
    final gnews = results[0];
    final guard = results[1];
    if (gnews.isEmpty && guard.isEmpty && gnewsError != null) {
      throw Exception(
          'GNews: $gnewsError'
          '${guardianError != null ? '\nGuardian: $guardianError' : ''}');
    }

    // Merge and deduplicate by URL.
    final seen = <String>{};
    final merged = <Article>[];
    for (final list in results) {
      for (final article in list) {
        if (seen.add(article.url)) merged.add(article);
      }
    }
    return merged;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final newsProvider =
    AsyncNotifierProvider<NewsNotifier, List<Article>>(NewsNotifier.new);
