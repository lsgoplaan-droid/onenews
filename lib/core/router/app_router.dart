import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/news/data/models/article_model.dart';
import '../../features/news/presentation/article_detail_screen.dart';
import '../../features/news/presentation/home_screen.dart';
import '../../features/search/presentation/search_screen.dart';

/// Bridges Riverpod auth state → GoRouter's refreshListenable.
/// Uses ref.listen so it is notified on every auth state change without
/// the Provider being re-created.
class _RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  _RouterNotifier(this._ref) {
    _ref.listen<AsyncValue<dynamic>>(
      authStateProvider,
      (_, __) => notifyListeners(),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,

    redirect: (_, state) {
      final authAsync = ref.read(authStateProvider);

      // While the initial auth state is still loading, don't redirect.
      if (authAsync.isLoading) return null;

      final loggedIn = authAsync.valueOrNull != null;
      final onLogin = state.matchedLocation == '/login';

      if (!loggedIn && !onLogin) return '/login';
      if (loggedIn && onLogin) return '/';
      return null;
    },

    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/article',
        builder: (context, state) {
          final article = state.extra as Article;
          return ArticleDetailScreen(article: article);
        },
      ),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
    ],

    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
