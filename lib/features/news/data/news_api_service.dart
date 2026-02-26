import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/constants/app_constants.dart';
import 'models/article_model.dart';

class GNewsService {
  late final Dio _dio;

  GNewsService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.gNewsBaseUrl,
      queryParameters: {'token': dotenv.env['GNEWS_API_KEY'] ?? ''},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }

  Future<List<Article>> fetchTopHeadlines({
    required NewsCategory category,
    NewsSubcategory subcategory = NewsSubcategory.all,
  }) async {
    final params = <String, dynamic>{
      'topic': category.gNewsCategory,
      'max': AppConstants.newsPageSize,
      'lang': 'en',
    };

    final country = subcategory.gNewsCountry;
    if (country != null) params['country'] = country;

    final extraQ = subcategory.extraQuery;
    if (extraQ != null) params['q'] = extraQ;

    final response = await _dio.get('/top-headlines', queryParameters: params);
    return (response.data['articles'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .where((a) => a['title'] != null && a['url'] != null)
        .map((a) => Article.fromGNews(a, category: category.label))
        .toList();
  }

  Future<List<Article>> search(String query) async {
    final response = await _dio.get('/search', queryParameters: {
      'q': query,
      'lang': 'en',
      'max': AppConstants.newsPageSize,
    });

    return (response.data['articles'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .where((a) => a['title'] != null && a['url'] != null)
        .map((a) => Article.fromGNews(a))
        .toList();
  }
}
