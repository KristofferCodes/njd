import 'dart:developer';

import '../../../services/network_service.dart';
import '../../domain/abstract_repo.dart';
import '../models/article_model.dart';

class ArticleRepositoryImpl extends ArticleRepository {
  final NetworkService networkService;

  ArticleRepositoryImpl(this.networkService);

  @override
  Future<ArticleResponse> getArticles({int page = 1, int perPage = 10}) async {
    try {
      final response = await networkService.call(
        '/api/articles/get',
        RequestMethod.get,
        data: {'page': page, 'per_page': perPage},
        requireAuth: true,
      );
      return ArticleResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Get articles error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ArticleResponse> searchArticles({
    required String query,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final response = await networkService.call(
        '/api/articles/get',
        RequestMethod.get,
        data: {'query': query, 'page': page, 'per_page': perPage},
        requireAuth: true,
      );
      return ArticleResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Search articles error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}
