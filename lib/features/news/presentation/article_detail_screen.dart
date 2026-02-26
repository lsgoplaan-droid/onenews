import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models/article_model.dart';
import '../../favorites/providers/favorites_provider.dart';

class ArticleDetailScreen extends ConsumerWidget {
  const ArticleDetailScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFav = ref.watch(isFavoriteProvider(article.url));
    final surfaceColor = theme.colorScheme.surfaceContainerHighest;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: article.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: article.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: surfaceColor,
                        child: const Icon(Icons.newspaper, size: 60),
                      ),
                    )
                  : Container(
                      color: surfaceColor,
                      child: const Icon(Icons.newspaper, size: 60),
                    ),
            ),
            actions: [
              IconButton(
                icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_outline),
                onPressed: () {
                  if (isFav) {
                    ref.read(favoritesProvider.notifier).remove(article.url);
                  } else {
                    ref.read(favoritesProvider.notifier).add(article);
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () => Share.share(
                  '${article.title}\n\n${article.url}',
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Source and date
                  Row(
                    children: [
                      if (article.sourceName != null)
                        Chip(
                          label: Text(article.sourceName!),
                          visualDensity: VisualDensity.compact,
                        ),
                      const Spacer(),
                      if (article.publishedAt != null)
                        Text(
                          DateFormat('MMM d, yyyy · h:mm a')
                              .format(article.publishedAt!),
                          style: theme.textTheme.labelSmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    article.title,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Author
                  if (article.author != null && article.author!.isNotEmpty)
                    Text(
                      'By ${article.author}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  const Divider(height: 24),

                  // Description
                  if (article.description != null &&
                      article.description!.isNotEmpty) ...[
                    Text(
                      article.description!,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (article.content != null &&
                      article.content!.isNotEmpty) ...[
                    Text(
                      article.content!,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Read full article button
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Read Full Article'),
                      onPressed: () => _launchUrl(context, article.url),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open article')),
        );
      }
    }
  }
}
