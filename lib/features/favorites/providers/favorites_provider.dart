import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/favorites_repository.dart';
import '../../news/data/models/article_model.dart';

final favoritesRepositoryProvider = Provider((_) => FavoritesRepository());

class FavoritesNotifier extends AsyncNotifier<List<Article>> {
  @override
  Future<List<Article>> build() async {
    final repo = ref.read(favoritesRepositoryProvider);
    return repo.fetchAll();
  }

  Future<void> add(Article article) async {
    final repo = ref.read(favoritesRepositoryProvider);
    await repo.add(article);
    ref.invalidateSelf();
  }

  Future<void> remove(String url) async {
    final repo = ref.read(favoritesRepositoryProvider);
    await repo.remove(url);
    // Optimistic update
    final current = state.valueOrNull ?? [];
    state = AsyncData(current.where((a) => a.url != url).toList());
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Article>>(
        FavoritesNotifier.new);

/// Quick boolean check — avoids watching the whole list.
final isFavoriteProvider = Provider.family<bool, String>((ref, url) {
  final favorites = ref.watch(favoritesProvider).valueOrNull ?? [];
  return favorites.any((a) => a.url == url);
});
