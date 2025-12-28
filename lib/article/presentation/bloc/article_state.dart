import 'package:equatable/equatable.dart';

import '../../data/models/article_model.dart';

abstract class ArticleState extends Equatable {
  const ArticleState();

  @override
  List<Object?> get props => [];
}

class ArticleInitialState extends ArticleState {
  const ArticleInitialState();
}

class ArticleLoadingState extends ArticleState {
  const ArticleLoadingState();
}

class ArticleLoadedState extends ArticleState {
  final ArticleResponse articleResponse;
  final int currentPage;
  final bool isLoadingMore;
  final String? searchQuery;

  const ArticleLoadedState({
    required this.articleResponse,
    this.currentPage = 1,
    this.isLoadingMore = false,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [
    articleResponse,
    currentPage,
    isLoadingMore,
    searchQuery,
  ];

  ArticleLoadedState copyWith({
    ArticleResponse? articleResponse,
    int? currentPage,
    bool? isLoadingMore,
    String? searchQuery,
  }) {
    return ArticleLoadedState(
      articleResponse: articleResponse ?? this.articleResponse,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ArticleErrorState extends ArticleState {
  final String message;

  const ArticleErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
