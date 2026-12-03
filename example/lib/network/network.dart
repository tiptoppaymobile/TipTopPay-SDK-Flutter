
import 'package:tiptoppay_sdk_example/network/response.dart';
import 'package:dio/dio.dart' as dio;

class Network {
  final _dio = dio.Dio();

  Network(String url) {
    _initDio(url);
  }

  void _initDio(String url) {
    _dio.options
      ..baseUrl = url
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(
      dio.LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  Future<Response> get(
      String url, {
        required Map<String, dynamic> query,
        required Map<String, String> headers,
      }) async {
    return _dio.get(
      url,
      queryParameters: query,
      options: dio.Options(headers: headers),
    ).then(_toResponse);
  }

  Future<Response> post(
      String url, {
        required Map<String, dynamic> query,
        required Map<String, dynamic> body,
        required Map<String, String> headers,
      }) async {
    return _dio.post(
      url,
      queryParameters: query,
      data: body,
      options: dio.Options(headers: headers),
    ).then(_toResponse);
  }

  Response _toResponse(dio.Response r) {
    final response = Response.fromJson(r.data);
    return response;
  }
}