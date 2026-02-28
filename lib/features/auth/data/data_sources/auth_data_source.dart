import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/errors/api_error_handler.dart';
import 'package:mobile/core/errors/api_failure.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/auth/data/models/login_model.dart';
import 'package:mobile/features/auth/data/services/auth_service.dart';

abstract class AuthDataSource {
  ResultFuture<LoginModel> login({
    required String email,
    required String password,
  });
}

class AuthDataSourceImpl implements AuthDataSource {
  final AuthService _service;

  AuthDataSourceImpl(AuthService service) : _service = service;

  @override
  ResultFuture<LoginModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _service.login(email, password);
      return right(user);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }
}
