import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../services/network_service.dart';
import '../../../utils/color.dart';
import '../../data/models/article_model.dart' as article_models;
import '../../data/repository/repo_impl.dart';
import '../bloc/article_bloc.dart';
import '../bloc/article_event.dart';
import '../bloc/article_state.dart';
import '../widgets/article_pdf_viewer.dart';

class Article extends StatefulWidget {
  const Article({super.key});

  @override
  State<Article> createState() => _ArticleState();
}

class _ArticleState extends State<Article> {
  late ArticleBloc _articleBloc;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<article_models.Article> _allArticles = [];
  List<article_models.Article> _filteredArticles = [];

  // Default images to use when cover_image is null
  final List<String> _defaultImages = ['assets/png/dummy_image.png'];

  @override
  void initState() {
    super.initState();
    _articleBloc = ArticleBloc(ArticleRepositoryImpl(NetworkService()));
    _articleBloc.add(const GetArticlesEvent());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _articleBloc.close();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = _articleBloc.state;
      if (state is ArticleLoadedState && !state.isLoadingMore) {
        final nextPage = state.currentPage + 1;
        final hasMore = state.articleResponse.data?.nextPageUrl != null;
        if (hasMore) {
          _articleBloc.add(
            GetArticlesEvent(page: nextPage, isLoadingMore: true),
          );
        }
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredArticles = _allArticles;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredArticles = _allArticles.where((article) {
          final title = article.title?.toLowerCase() ?? '';
          final description = article.description?.toLowerCase() ?? '';
          final categoryName = article.category?.name?.toLowerCase() ?? '';
          final tags =
              article.tags
                  ?.map((tag) => tag.name?.toLowerCase() ?? '')
                  .join(' ') ??
              '';

          return title.contains(lowerQuery) ||
              description.contains(lowerQuery) ||
              categoryName.contains(lowerQuery) ||
              tags.contains(lowerQuery);
        }).toList();
      }
    });
  }

  String _getDefaultImage(int index) {
    return _defaultImages[index % _defaultImages.length];
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _articleBloc,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'News and Article',
            style: TextStyle(
              fontSize: 18.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: false,
          automaticallyImplyLeading: false,
        ),
        body: BlocListener<ArticleBloc, ArticleState>(
          listener: (context, state) {
            if (state is ArticleLoadedState) {
              setState(() {
                _allArticles = state.articleResponse.data?.articles ?? [];
                _filteredArticles = _searchController.text.isEmpty
                    ? _allArticles
                    : _allArticles.where((article) {
                        final lowerQuery = _searchController.text.toLowerCase();
                        final title = article.title?.toLowerCase() ?? '';
                        final description =
                            article.description?.toLowerCase() ?? '';
                        final categoryName =
                            article.category?.name?.toLowerCase() ?? '';
                        final tags =
                            article.tags
                                ?.map((tag) => tag.name?.toLowerCase() ?? '')
                                .join(' ') ??
                            '';

                        return title.contains(lowerQuery) ||
                            description.contains(lowerQuery) ||
                            categoryName.contains(lowerQuery) ||
                            tags.contains(lowerQuery);
                      }).toList();
              });
            }
          },
          child: BlocBuilder<ArticleBloc, ArticleState>(
            builder: (context, state) {
              if (state is ArticleLoadingState) {
                return Center(
                  child: CircularProgressIndicator(color: kPinkyColor),
                );
              }

              if (state is ArticleErrorState) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${state.message}'),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () =>
                            _articleBloc.add(const GetArticlesEvent()),
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Color(0xFFF5F5F5)),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'search an article',
                            hintStyle: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: Colors.grey,
                              fontWeight: FontWeight.w400,
                            ),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Icon(
                                Icons.search,
                                color: Colors.grey,
                                size: 24,
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Article Cards
                      if (_filteredArticles.isEmpty &&
                          _searchController.text.isNotEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 50.h),
                            child: Text(
                              'No articles found',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      else
                        ...List.generate(_filteredArticles.length, (index) {
                          final article = _filteredArticles[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: _buildArticleCard(
                              context: context,
                              article: article,
                              defaultImage: _getDefaultImage(index),
                            ),
                          );
                        }),

                      // Loading indicator for pagination
                      if (state is ArticleLoadedState && state.isLoadingMore)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: CircularProgressIndicator(color: kPinkyColor),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildArticleCard({
    required BuildContext context,
    required article_models.Article article,
    required String defaultImage,
  }) {
    final imageToShow = article.coverImage ?? defaultImage;
    final isNetworkImage = article.coverImage != null;

    return GestureDetector(
      onTap: () {
        debugPrint("Article tapped: ${article.title}");
        if (article.file?.url != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArticlePdfViewer(
                pdfUrl: article.file!.url!,
                title: article.title ?? 'Article',
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Article Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: isNetworkImage
                  ? Image.network(
                      imageToShow,
                      width: double.infinity,
                      height: 175.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          defaultImage,
                          width: double.infinity,
                          height: 175.h,
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(
                      imageToShow,
                      width: double.infinity,
                      height: 175.h,
                      fit: BoxFit.cover,
                    ),
            ),

            // Article Content
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.w, horizontal: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title ?? 'Lorem Ipsum is simply dummy text',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    article.description ??
                        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500\'s',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
