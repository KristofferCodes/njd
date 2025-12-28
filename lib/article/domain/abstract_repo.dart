import '../data/models/article_model.dart';

abstract class ArticleRepository {
  Future<ArticleResponse> getArticles({int page = 1, int perPage = 10});

  Future<ArticleResponse> searchArticles({
    required String query,
    int page = 1,
    int perPage = 10,
  });
}
