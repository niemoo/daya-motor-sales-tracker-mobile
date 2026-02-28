import 'package:equatable/equatable.dart';

sealed class ApiFailure extends Equatable {
  final String message;
  const ApiFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends ApiFailure {
  const NetworkFailure({required super.message});
}

class ServerFailure extends ApiFailure {
  final int? statusCode;
  const ServerFailure({required super.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class AuthFailure extends ApiFailure {
  final int? statusCode;
  const AuthFailure({required super.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class ValidationFailure extends ApiFailure {
  final int? statusCode;
  final Map<String, dynamic> errors;
  const ValidationFailure({
    required super.message,
    this.statusCode,
    required this.errors,
  });

  @override
  List<Object?> get props => [message, statusCode, errors];
}

class UnexpectedFailure extends ApiFailure {
  const UnexpectedFailure({required super.message});
}
