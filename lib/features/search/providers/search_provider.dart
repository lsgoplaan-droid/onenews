import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../news/data/models/article_model.dart';
import '../../news/providers/news_provider.dart';

final searchQueryProvider = StateProvider<String>((_) => '');

class SearchNotifier extends AsyncNotifier<List<Article>> {
  Timer? _debounce;

  @override
  Future<List<Article>> build() async {
    final query = ref.watch(searchQueryProvider);
    if (query.trim().isEmpty) return [];

    // Debounce: wait 500ms after the last keystroke.
    _debounce?.cancel();
    final completer = Completer<List<Article>>();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final service = ref.read(gNewsServiceProvider);
        final results = await service.search(query.trim());
        completer.complete(results);
      } catch (e) {
        completer.completeError(e);
      }
    });

    ref.onDispose(() => _debounce?.cancel());

    return completer.future;
  }
}

final searchProvider =
    AsyncNotifierProvider<SearchNotifier, List<Article>>(SearchNotifier.new);
