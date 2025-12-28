import 'package:equatable/equatable.dart';

abstract class ArticleEvent extends Equatable {
  const ArticleEvent();

  @override
  List<Object?> get props => [];
}

class GetArticlesEvent extends ArticleEvent {
  final int page;
  final int perPage;
  final bool isLoadingMore;

  const GetArticlesEvent({
    this.page = 1,
    this.perPage = 10,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [page, perPage, isLoadingMore];
}

class SearchArticlesEvent extends ArticleEvent {
  final String query;
  final int page;
  final int perPage;
  final bool isLoadingMore;

  const SearchArticlesEvent({
    required this.query,
    this.page = 1,
    this.perPage = 10,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [query, page, perPage, isLoadingMore];
}

class ClearSearchEvent extends ArticleEvent {
  const ClearSearchEvent();
}
