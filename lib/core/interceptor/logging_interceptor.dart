import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {
  static const _divider =
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print(_divider);
    print(
      '➡️  REQUEST [${options.method}] => ${options.baseUrl}${options.path}',
    );
    print('Headers: ${options.headers}');
    if (options.data != null) print('Body: ${options.data}');
    if (options.queryParameters.isNotEmpty) {
      print('Query: ${options.queryParameters}');
    }
    print(_divider);
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print(_divider);
    print(
      '✅  RESPONSE [${response.statusCode}] => ${response.requestOptions.baseUrl}${response.requestOptions.path}',
    );
    print('Data: ${response.data}');
    print(_divider);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print(_divider);
    print(
      '❌  ERROR [${err.response?.statusCode}] => ${err.requestOptions.baseUrl}${err.requestOptions.path}',
    );
    print('Type: ${err.type}');
    print('Message: ${err.message}');
    if (err.response?.data != null) print('Response: ${err.response?.data}');
    print(_divider);
    handler.next(err);
  }
}
