class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.articleUrl,
    required this.sourceName,
    required this.category,
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String summary;
  final String imageUrl;
  final String articleUrl;
  final String sourceName;
  final String category;
  final DateTime publishedAt;

  bool get hasImage => imageUrl.trim().isNotEmpty;

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    final rawDate = json['publishedAt']?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();

    return NewsArticle(
      id: json['id']?.toString() ?? '',
      title: (json['title']?.toString() ?? '').trim(),
      summary: (json['summary']?.toString() ?? '').trim(),
      imageUrl: (json['imageUrl']?.toString() ?? '').trim(),
      articleUrl: (json['articleUrl']?.toString() ?? '').trim(),
      sourceName: (json['sourceName']?.toString() ?? '').trim(),
      category: (json['category']?.toString() ?? 'كرة قدم').trim(),
      publishedAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'imageUrl': imageUrl,
      'articleUrl': articleUrl,
      'sourceName': sourceName,
      'category': category,
      'publishedAt': publishedAt.toUtc().toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NewsArticle && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
