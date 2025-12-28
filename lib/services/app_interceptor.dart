import 'package:dio/dio.dart';

class AppInterceptor extends Interceptor {
  String authToken;

  AppInterceptor(this.authToken);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (authToken.isNotEmpty) {
      options.headers.addAll({"Authorization": "Bearer $authToken"});
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    if (response.statusCode! >= 200 && response.statusCode! < 400) {
      response.statusCode = 200;
    } else if (response.statusCode == 401) {}
    return super.onResponse(response, handler);
  }
}
