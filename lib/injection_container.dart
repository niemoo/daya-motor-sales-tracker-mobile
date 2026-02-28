import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:mobile/core/local/secure_token_storage.dart';
import 'package:mobile/core/local/token_storage.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/features/auth/data/data_sources/auth_data_source.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/data/services/auth_service.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/domain/use_cases/login_use_case.dart';
import 'package:mobile/features/auth/presentation/cubit/login_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  _initCore();
  _initAuth();
}

void _initCore() {
  sl.registerLazySingleton<FlutterSecureStorage>(() => FlutterSecureStorage());

  sl.registerLazySingleton<TokenStorage>(() => SecureTokenStorage(sl()));

  sl.registerLazySingleton<Dio>(() => DioClient.create(sl()));
}

void _initAuth() {
  sl.registerLazySingleton<AuthService>(() => AuthService(sl<Dio>()));

  sl.registerLazySingleton<AuthDataSource>(() => AuthDataSourceImpl(sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dataSource: sl(), tokenStorage: sl()),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl()));

  sl.registerFactory(() => LoginCubit(sl()));
}
