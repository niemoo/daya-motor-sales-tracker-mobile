import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:mobile/core/local/secure_token_storage.dart';
import 'package:mobile/core/local/shared_prefs_user_storage.dart';
import 'package:mobile/core/local/token_storage.dart';
import 'package:mobile/core/local/user_storage.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/features/attendances/data/data_sources/attendance_data_source.dart';
import 'package:mobile/features/attendances/data/repositories/attendance_repository_impl.dart';
import 'package:mobile/features/attendances/data/services/attendance_service.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';
import 'package:mobile/features/attendances/domain/use_cases/add_attendance_items_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/attendance_history_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/attendance_items_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/checkin_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/checkout_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/general_store_lists_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/part_lists_use_case.dart';
import 'package:mobile/features/attendances/domain/use_cases/statistic_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/add_attendance_items/add_attendance_items_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history/attendance_history_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_items/attendance_items_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkin/checkin_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkout/checkout_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/general_store_lists/general_store_lists_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/part_lists/part_lists_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic/statistic_cubit.dart';
import 'package:mobile/features/auth/data/data_sources/auth_data_source.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/data/services/auth_service.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/domain/use_cases/login_use_case.dart';
import 'package:mobile/features/auth/presentation/cubit/login/login_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/session/session_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  await _initCore();
  _initAuth();
  _initAttendances();
}

Future<void> _initCore() async {
  sl.registerLazySingleton<FlutterSecureStorage>(() => FlutterSecureStorage());

  final sharedPreferences = await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  sl.registerLazySingleton<TokenStorage>(() => SecureTokenStorage(sl()));

  sl.registerLazySingleton<UserStorage>(() => SharedPrefsUserStorage());

  sl.registerLazySingleton<Dio>(() => DioClient.create(sl()));
}

void _initAuth() {
  sl.registerLazySingleton<AuthService>(() => AuthService(sl<Dio>()));

  sl.registerLazySingleton<AuthDataSource>(() => AuthDataSourceImpl(sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      dataSource: sl(),
      tokenStorage: sl(),
      userStorage: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl()));

  sl.registerFactory(() => LoginCubit(sl()));

  sl.registerFactory(() => SessionCubit(sl(), sl()));
}

void _initAttendances() {
  sl.registerLazySingleton<AttendanceService>(
    () => AttendanceService(sl<Dio>()),
  );

  sl.registerLazySingleton<AttendanceDataSource>(
    () => AttendanceDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton(() => AddAttendanceItemsUseCase(sl()));
  sl.registerLazySingleton(() => AttendanceHistoryUseCase(sl()));
  sl.registerLazySingleton(() => AttendanceItemsUseCase(sl()));
  sl.registerLazySingleton(() => CheckinUseCase(sl()));
  sl.registerLazySingleton(() => CheckoutUseCase(sl()));
  sl.registerLazySingleton(() => GeneralStoreListsUseCase(sl()));
  sl.registerLazySingleton(() => PartListsUseCase(sl()));
  sl.registerLazySingleton(() => StatisticUseCase(sl()));

  sl.registerFactory(() => AddAttendanceItemsCubit(sl()));
  sl.registerFactory(() => AttendanceHistoryCubit(sl()));
  sl.registerFactory(() => AttendanceItemsCubit(sl()));
  sl.registerFactory(() => CheckinCubit(sl()));
  sl.registerFactory(() => CheckoutCubit(sl()));
  sl.registerFactory(() => GeneralStoreListsCubit(sl()));
  sl.registerFactory(() => PartListsCubit(sl()));
  sl.registerFactory(() => StatisticCubit(sl()));
}
