import 'package:dio/dio.dart';

class DioHelper {
  static late Dio dio;
  static void init({Dio? client}) {
    dio = client ??
        Dio(
          BaseOptions(
            baseUrl: 'https://newsapi.org/',
            receiveDataWhenStatusError: true,
          ),
        );
  }

  /// NewsAPI accepts the key in the `X-Api-Key` header, which keeps it out of
  /// the URL, the error messages and any log that prints the request.
  static Future<Response> getData({
    required String urlPath,
    required Map<String, dynamic> query,
    String? apiKey,
  }) async {
    return await dio.get(
      '${Uri(path: urlPath)}',
      queryParameters: query,
      options: Options(headers: {if (apiKey != null) 'X-Api-Key': apiKey}),
    );
  }
}
