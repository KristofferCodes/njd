import 'dart:convert';

ArticleResponse articleResponseFromJson(String str) =>
    ArticleResponse.fromJson(json.decode(str));

String articleResponseToJson(ArticleResponse data) =>
    json.encode(data.toJson());

class ArticleResponse {
  int? status;
  String? message;
  ArticleData? data;
  List<dynamic>? error;

  ArticleResponse({this.status, this.message, this.data, this.error});

  factory ArticleResponse.fromJson(Map<String, dynamic> json) =>
      ArticleResponse(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : ArticleData.fromJson(json["data"]),
        error: json["error"] == null
            ? []
            : List<dynamic>.from(json["error"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data?.toJson(),
    "error": error == null ? [] : List<dynamic>.from(error!.map((x) => x)),
  };
}

class ArticleData {
  List<Article>? articles;
  int? currentPage;
  int? perPage;
  int? total;
  String? firstPageUrl;
  String? prevPageUrl;
  String? nextPageUrl;
  String? lastPageUrl;

  ArticleData({
    this.articles,
    this.currentPage,
    this.perPage,
    this.total,
    this.firstPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.lastPageUrl,
  });

  factory ArticleData.fromJson(Map<String, dynamic> json) => ArticleData(
    articles: json["articles"] == null
        ? []
        : List<Article>.from(json["articles"]!.map((x) => Article.fromJson(x))),
    currentPage: json["current_page"],
    perPage: json["per_page"],
    total: json["total"],
    firstPageUrl: json["first_page_url"],
    prevPageUrl: json["prev_page_url"],
    nextPageUrl: json["next_page_url"],
    lastPageUrl: json["last_page_url"],
  );

  Map<String, dynamic> toJson() => {
    "articles": articles == null
        ? []
        : List<dynamic>.from(articles!.map((x) => x.toJson())),
    "current_page": currentPage,
    "per_page": perPage,
    "total": total,
    "first_page_url": firstPageUrl,
    "prev_page_url": prevPageUrl,
    "next_page_url": nextPageUrl,
    "last_page_url": lastPageUrl,
  };
}

class Article {
  int? id;
  String? title;
  String? description;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  String? coverImage;
  ArticleFile? file;
  Category? category;
  List<Tag>? tags;
  List<dynamic>? relatedArticles;

  Article({
    this.id,
    this.title,
    this.description,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.coverImage,
    this.file,
    this.category,
    this.tags,
    this.relatedArticles,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
    id: json["id"],
    title: json["title"],
    description: json["description"],
    isActive: json["is_active"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    coverImage: json["cover_image"],
    file: json["file"] == null ? null : ArticleFile.fromJson(json["file"]),
    category: json["category"] == null
        ? null
        : Category.fromJson(json["category"]),
    tags: json["tags"] == null
        ? []
        : List<Tag>.from(json["tags"]!.map((x) => Tag.fromJson(x))),
    relatedArticles: json["related_articles"] == null
        ? []
        : List<dynamic>.from(json["related_articles"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "description": description,
    "is_active": isActive,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "cover_image": coverImage,
    "file": file?.toJson(),
    "category": category?.toJson(),
    "tags": tags == null
        ? []
        : List<dynamic>.from(tags!.map((x) => x.toJson())),
    "related_articles": relatedArticles == null
        ? []
        : List<dynamic>.from(relatedArticles!.map((x) => x)),
  };
}

class ArticleFile {
  String? name;
  String? url;
  int? size;
  String? formattedSize;
  String? type;
  String? extension;

  ArticleFile({
    this.name,
    this.url,
    this.size,
    this.formattedSize,
    this.type,
    this.extension,
  });

  factory ArticleFile.fromJson(Map<String, dynamic> json) => ArticleFile(
    name: json["name"],
    url: json["url"],
    size: json["size"],
    formattedSize: json["formatted_size"],
    type: json["type"],
    extension: json["extension"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "url": url,
    "size": size,
    "formatted_size": formattedSize,
    "type": type,
    "extension": extension,
  };
}

class Category {
  int? id;
  String? name;
  String? description;

  Category({this.id, this.name, this.description});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json["id"],
    name: json["name"],
    description: json["description"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
  };
}

class Tag {
  int? id;
  String? name;
  String? slug;
  String? color;

  Tag({this.id, this.name, this.slug, this.color});

  factory Tag.fromJson(Map<String, dynamic> json) => Tag(
    id: json["id"],
    name: json["name"],
    slug: json["slug"],
    color: json["color"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "slug": slug,
    "color": color,
  };
}
