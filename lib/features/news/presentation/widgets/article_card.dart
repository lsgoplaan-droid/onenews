import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../favorites/providers/favorites_provider.dart';
import '../../data/models/article_model.dart';

class ArticleCard extends ConsumerWidget {
  const ArticleCard({super.key, required this.article, this.isGrid = false});

  final Article article;
  final bool isGrid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFav = ref.watch(isFavoriteProvider(article.url));

    if (isGrid) return _GridCard(article: article, isFav: isFav, theme: theme);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: () => context.push('/article', extra: article),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(url: article.imageUrl, size: 100),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${article.sourceName ?? ''} · ${_time(article.publishedAt)}',
                            style: theme.textTheme.labelSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _FavButton(article: article, isFav: isFav, ref: ref),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _time(DateTime? dt) =>
      dt != null ? timeago.format(dt, allowFromNow: true) : '';
}

class _GridCard extends StatelessWidget {
  const _GridCard(
      {required this.article, required this.isFav, required this.theme});
  final Article article;
  final bool isFav;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/article', extra: article),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Thumbnail(url: article.imageUrl, size: double.infinity),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      article.sourceName ?? '',
                      style: theme.textTheme.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url, required this.size});
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (url == null || url!.isEmpty) {
      return Container(
        width: size == double.infinity ? null : size,
        height: size == double.infinity ? null : size,
        color: bg,
        child: const Icon(Icons.article_outlined, size: 40),
      );
    }
    return CachedNetworkImage(
      imageUrl: url!,
      width: size == double.infinity ? null : size,
      height: size == double.infinity ? null : size,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: bg),
      errorWidget: (_, __, ___) => Container(
        color: bg,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }
}

class _FavButton extends StatelessWidget {
  const _FavButton(
      {required this.article, required this.isFav, required this.ref});
  final Article article;
  final bool isFav;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 20,
      icon: Icon(
        isFav ? Icons.bookmark : Icons.bookmark_outline,
        color: isFav ? Theme.of(context).colorScheme.primary : null,
      ),
      onPressed: () {
        if (isFav) {
          ref.read(favoritesProvider.notifier).remove(article.url);
        } else {
          ref.read(favoritesProvider.notifier).add(article);
        }
      },
    );
  }
}
