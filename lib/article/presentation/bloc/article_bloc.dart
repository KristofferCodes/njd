import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/article_model.dart';
import '../../domain/abstract_repo.dart';
import 'article_event.dart';
import 'article_state.dart';

class ArticleBloc extends Bloc<ArticleEvent, ArticleState> {
  final ArticleRepository repository;

  ArticleBloc(this.repository) : super(const ArticleInitialState()) {
    on<GetArticlesEvent>(_onGetArticles);
    on<SearchArticlesEvent>(_onSearchArticles);
    on<ClearSearchEvent>(_onClearSearch);
  }

  Future<void> _onGetArticles(
    GetArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      if (event.isLoadingMore && state is ArticleLoadedState) {
        // Loading more articles
        final currentState = state as ArticleLoadedState;
        emit(currentState.copyWith(isLoadingMore: true));

        final response = await repository.getArticles(
          page: event.page,
          perPage: event.perPage,
        );

        // Combine existing articles with new ones
        final existingArticles =
            currentState.articleResponse.data?.articles ?? [];
        final newArticles = response.data?.articles ?? [];
        final combinedArticles = [...existingArticles, ...newArticles];

        // Create combined response
        final combinedData = ArticleData(
          articles: combinedArticles,
          currentPage: response.data?.currentPage,
          perPage: response.data?.perPage,
          total: response.data?.total,
          firstPageUrl: response.data?.firstPageUrl,
          prevPageUrl: response.data?.prevPageUrl,
          nextPageUrl: response.data?.nextPageUrl,
          lastPageUrl: response.data?.lastPageUrl,
        );

        final combinedResponse = ArticleResponse(
          status: response.status,
          message: response.message,
          data: combinedData,
          error: response.error,
        );

        emit(
          ArticleLoadedState(
            articleResponse: combinedResponse,
            currentPage: event.page,
            isLoadingMore: false,
          ),
        );
      } else {
        // Initial load
        emit(const ArticleLoadingState());

        final response = await repository.getArticles(
          page: event.page,
          perPage: event.perPage,
        );

        emit(
          ArticleLoadedState(
            articleResponse: response,
            currentPage: event.page,
          ),
        );
      }
    } catch (e) {
      emit(ArticleErrorState(e.toString()));
    }
  }

  Future<void> _onSearchArticles(
    SearchArticlesEvent event,
    Emitter<ArticleState> emit,
  ) async {
    try {
      if (event.isLoadingMore && state is ArticleLoadedState) {
        // Loading more search results
        final currentState = state as ArticleLoadedState;

        // Only load more if we're searching the same query
        if (currentState.searchQuery == event.query) {
          emit(currentState.copyWith(isLoadingMore: true));

          final response = await repository.searchArticles(
            query: event.query,
            page: event.page,
            perPage: event.perPage,
          );

          // Combine existing articles with new ones
          final existingArticles =
              currentState.articleResponse.data?.articles ?? [];
          final newArticles = response.data?.articles ?? [];
          final combinedArticles = [...existingArticles, ...newArticles];

          // Create combined response
          final combinedData = ArticleData(
            articles: combinedArticles,
            currentPage: response.data?.currentPage,
            perPage: response.data?.perPage,
            total: response.data?.total,
            firstPageUrl: response.data?.firstPageUrl,
            prevPageUrl: response.data?.prevPageUrl,
            nextPageUrl: response.data?.nextPageUrl,
            lastPageUrl: response.data?.lastPageUrl,
          );

          final combinedResponse = ArticleResponse(
            status: response.status,
            message: response.message,
            data: combinedData,
            error: response.error,
          );

          emit(
            ArticleLoadedState(
              articleResponse: combinedResponse,
              currentPage: event.page,
              isLoadingMore: false,
              searchQuery: event.query,
            ),
          );
        }
      } else {
        // Initial search
        emit(const ArticleLoadingState());

        final response = await repository.searchArticles(
          query: event.query,
          page: event.page,
          perPage: event.perPage,
        );

        emit(
          ArticleLoadedState(
            articleResponse: response,
            currentPage: event.page,
            searchQuery: event.query,
          ),
        );
      }
    } catch (e) {
      emit(ArticleErrorState(e.toString()));
    }
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<ArticleState> emit,
  ) async {
    // Reload all articles
    add(const GetArticlesEvent(page: 1));
  }
}
