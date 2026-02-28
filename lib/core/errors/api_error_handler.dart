// lib/core/errors/api_error_handler.dart
import 'package:dio/dio.dart';
import 'api_failure.dart';

class ApiErrorHandler {
  const ApiErrorHandler._();

  static ApiFailure handle(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkFailure(
          message: 'Connection timeout. Please check your internet connection.',
        );
      case DioExceptionType.sendTimeout:
        return const NetworkFailure(
          message: 'Request timeout. Server is taking too long to respond.',
        );
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(
          message: 'Response timeout. Server is taking too long to send data.',
        );
      case DioExceptionType.connectionError:
        return const NetworkFailure(
          message:
              'No internet connection. Please check your network settings.',
        );
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          message: 'SSL certificate error. Connection is not secure.',
        );
      case DioExceptionType.badResponse:
        return _handleBadResponse(error);
      case DioExceptionType.cancel:
        return const UnexpectedFailure(message: 'Request was cancelled.');
      case DioExceptionType.unknown:
        final errorStr = error.error.toString();
        if (errorStr.contains('SocketException')) {
          return const NetworkFailure(
            message:
                'No internet connection. Please check your network settings.',
          );
        }
        if (errorStr.contains('HandshakeException')) {
          return const NetworkFailure(
            message: 'Secure connection failed. Please try again.',
          );
        }
        return UnexpectedFailure(
          message:
              'An unexpected error occurred: ${error.error ?? "Unknown error"}',
        );
    }
  }

  static ApiFailure _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    String message = 'An error occurred on the server.';

    if (data is Map<String, dynamic>) {
      message = data['message'] as String? ?? message;

      if (data.containsKey('errors') && data['errors'] is Map) {
        return ValidationFailure(
          message: message,
          statusCode: statusCode,
          errors: Map<String, dynamic>.from(data['errors'] as Map),
        );
      }
    }

    switch (statusCode) {
      case 400:
        return ServerFailure(
          message: message.isEmpty ? 'Bad request.' : message,
          statusCode: statusCode,
        );
      case 401:
        return AuthFailure(
          message: message.isEmpty
              ? 'Session expired. Please login again.'
              : message,
          statusCode: statusCode,
        );
      case 403:
        return AuthFailure(
          message: message.isEmpty ? 'Access denied.' : message,
          statusCode: statusCode,
        );
      case 404:
        return ServerFailure(
          message: message.isEmpty ? 'Resource not found.' : message,
          statusCode: statusCode,
        );
      case 422:
        return ServerFailure(
          message: message.isEmpty ? 'Unprocessable content.' : message,
          statusCode: statusCode,
        );
      case 429:
        return ServerFailure(
          message: 'Too many requests. Please wait a moment.',
          statusCode: statusCode,
        );
      case 500:
        return ServerFailure(
          message: 'Internal server error. Please try again later.',
          statusCode: statusCode,
        );
      case 502:
        return ServerFailure(
          message: 'Bad gateway. Server is temporarily unavailable.',
          statusCode: statusCode,
        );
      case 503:
        return ServerFailure(
          message: 'Service unavailable. Please try again later.',
          statusCode: statusCode,
        );
      case 504:
        return ServerFailure(
          message: 'Gateway timeout. Server is taking too long to respond.',
          statusCode: statusCode,
        );
      default:
        return ServerFailure(
          message: message.isEmpty
              ? 'Server error (${statusCode ?? "unknown"}).'
              : message,
          statusCode: statusCode,
        );
    }
  }
}
