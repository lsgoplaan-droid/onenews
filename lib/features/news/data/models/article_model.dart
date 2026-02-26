class Article {
  final String title;
  final String? description;
  final String? content;
  final String url;
  final String? imageUrl;
  final String? sourceName;
  final DateTime? publishedAt;
  final String? category;
  final String? author;

  const Article({
    required this.title,
    required this.url,
    this.description,
    this.content,
    this.imageUrl,
    this.sourceName,
    this.publishedAt,
    this.category,
    this.author,
  });

  factory Article.fromGNews(Map<String, dynamic> json, {String? category}) {
    return Article(
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      content: json['content'] as String?,
      url: json['url'] as String? ?? '',
      imageUrl: json['image'] as String?,
      sourceName: (json['source'] as Map<String, dynamic>?)?['name'] as String?,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      category: category,
      author: null, // GNews does not provide an author field
    );
  }

  factory Article.fromGuardian(Map<String, dynamic> json, {String? category}) {
    final fields = json['fields'] as Map<String, dynamic>? ?? {};
    return Article(
      title: json['webTitle'] as String? ?? '',
      description: fields['trailText'] as String?,
      content: fields['bodyText'] as String?,
      url: json['webUrl'] as String? ?? '',
      imageUrl: fields['thumbnail'] as String?,
      sourceName: 'The Guardian',
      publishedAt: json['webPublicationDate'] != null
          ? DateTime.tryParse(json['webPublicationDate'] as String)
          : null,
      category: category,
      author: fields['byline'] as String?,
    );
  }

  factory Article.fromSupabase(Map<String, dynamic> json) {
    return Article(
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      url: json['article_url'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      sourceName: json['source'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toSupabase(String userId) => {
        'user_id': userId,
        'article_url': url,
        'title': title,
        'description': description,
        'image_url': imageUrl,
        'source': sourceName,
        'published_at': publishedAt?.toIso8601String(),
        'category': category,
      };
}
