import 'package:dio/dio.dart';
import 'package:mobile/core/interceptor/auth_interceptor.dart';
import 'package:mobile/core/interceptor/logging_interceptor.dart';
import 'package:mobile/core/local/token_storage.dart';

class DioClient {
  static const _baseUrl = 'https://optipart.niemoo.online/api';
  // static const _baseUrl = 'http://10.0.2.2:8000/api';
  static const _connectTimeout = Duration(seconds: 10);
  static const _receiveTimeout = Duration(seconds: 10);
  static const _sendTimeout = Duration(seconds: 10);

  static Dio create(TokenStorage tokenStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
        sendTimeout: _sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenStorage),
      LoggingInterceptor(),
    ]);

    return dio;
  }
}
