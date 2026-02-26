import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/constants/app_constants.dart';
import 'models/article_model.dart';

class GuardianApiService {
  late final Dio _dio;

  GuardianApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.guardianBaseUrl,
      queryParameters: {
        'api-key': dotenv.env['GUARDIAN_API_KEY'] ?? 'test',
        'show-fields': 'thumbnail,trailText,bodyText,byline',
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }

  Future<List<Article>> fetchArticles({
    required NewsCategory category,
    NewsSubcategory subcategory = NewsSubcategory.all,
    int page = 1,
  }) async {
    final params = <String, dynamic>{
      'section': category.guardianSection,
      'page-size': AppConstants.newsPageSize,
      'page': page,
      'order-by': 'newest',
    };

    // Guardian uses tags for region filtering
    final q = subcategory.extraQuery;
    if (q != null) params['q'] = q;

    if (subcategory == NewsSubcategory.uk) {
      params['tag'] = 'tone/news,world/uk';
    } else if (subcategory == NewsSubcategory.us) {
      params['tag'] = 'world/us';
    } else if (subcategory == NewsSubcategory.india) {
      params['tag'] = 'world/india';
    } else if (subcategory == NewsSubcategory.singapore) {
      params['tag'] = 'world/singapore';
    }

    final response = await _dio.get('/search', queryParameters: params);
    final results =
        (response.data['response']['results'] as List? ?? [])
            .cast<Map<String, dynamic>>();

    return results
        .map((r) => Article.fromGuardian(r, category: category.label))
        .toList();
  }
}
