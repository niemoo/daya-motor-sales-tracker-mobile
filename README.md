# Flutter Clean Architecture Template

A Flutter clean architecture template with Cubit, Dio + Retrofit, fpdart Either, and GetIt. Features centralized error handling, Bearer token auth, secure storage, and logging interceptor. Ready-to-use structure for scalable mobile apps.

---

## Tech Stack

| Layer                  | Library                                                                             |
| ---------------------- | ----------------------------------------------------------------------------------- |
| State Management       | [flutter_bloc](https://pub.dev/packages/flutter_bloc) — Cubit                       |
| Networking             | [dio](https://pub.dev/packages/dio) + [retrofit](https://pub.dev/packages/retrofit) |
| Functional Programming | [fpdart](https://pub.dev/packages/fpdart) — Either                                  |
| Dependency Injection   | [get_it](https://pub.dev/packages/get_it)                                           |
| Secure Storage         | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)           |
| Serialization          | [json_serializable](https://pub.dev/packages/json_serializable)                     |

---

## Project Structure

```
lib/
├── core/
│   ├── errors/
│   │   ├── api_failure.dart          # sealed class — NetworkFailure, ServerFailure, AuthFailure, etc.
│   │   └── api_error_handler.dart    # centralized Dio error mapping
│   ├── interceptors/
│   │   ├── auth_interceptor.dart     # auto-inject Bearer token + clear on 401
│   │   └── logging_interceptor.dart  # pretty request/response logs (debug only)
│   ├── local/
│   │   ├── token_storage.dart        # abstract interface
│   │   └── secure_token_storage.dart # FlutterSecureStorage implementation
│   ├── network/
│   │   └── dio_client.dart           # static factory with interceptors
│   └── utils/
│       └── typedefs.dart             # ResultFuture<T>, ApiResult<T>, ResultVoid
├── features/
│   └── your_feature/
│       ├── data/
│       │   ├── services/             # Retrofit @RestApi interface + generated .g.dart
│       │   ├── data_sources/         # calls service, builds FormData, returns Either
│       │   ├── models/               # json_serializable models + toEntity()
│       │   └── repositories/         # repository implementation — fold + toEntity()
│       ├── domain/
│       │   ├── entities/             # pure dart entities
│       │   ├── repositories/         # abstract repository contract
│       │   └── use_cases/            # single-responsibility use cases
│       └── presentation/
│           ├── cubit/                # cubit + state
│           └── pages/                # UI
├── injection_container.dart          # GetIt dependency registration
└── main.dart                         # entry point
```

---

## Architecture Flow

```
UI (Page)
  └── Cubit
        └── UseCase
              └── Repository (abstract)
                    └── RepositoryImpl
                          └── RemoteDataSource
                                └── RetrofitService (Dio)
```

Error flow:

```
DioException
  └── ApiErrorHandler.handle()
        └── ApiFailure (sealed)
              └── Either<ApiFailure, T>
                    └── Cubit state
                          └── UI switch (exhaustive)
```

---

## Getting Started

### 1. Clone the repo

```bash
git clone https://github.com/yourusername/flutter-clean-architecture-template.git
cd flutter-clean-architecture-template
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Set your base URL

In `injection_container.dart`:

```dart
const _baseUrl = 'https://your-api.com/api';
```

### 4. Run code generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5. Run the app

```bash
flutter run
```

---

## Adding a New Feature

1. Create folder `lib/features/your_feature/`
2. Add `domain/entities/`, `domain/repositories/`, `domain/use_cases/`
3. Add `data/services/`, `data/models/`, `data/data_sources/`, `data/repositories/`
4. Add `presentation/cubit/`, `presentation/pages/`
5. Register dependencies in `injection_container.dart`:

```dart
void _initYourFeature() {
  sl.registerLazySingleton<YourRemoteDataSource>(
    () => YourRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<YourRepository>(
    () => YourRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => YourUseCase(sl()));
  sl.registerFactory(() => YourCubit(useCase: sl()));
}
```

---

## Error Handling

All API errors are handled centrally via `ApiErrorHandler` and mapped to a `sealed class ApiFailure`:

```dart
sealed class ApiFailure {
  NetworkFailure    // timeout, no internet, SSL
  AuthFailure       // 401, 403
  ServerFailure     // 400, 404, 422, 500, 502, 503, 504
  ValidationFailure // 422 with field errors map
  UnexpectedFailure // unknown/catch-all
}
```

Handle in UI:

```dart
switch (state.failure) {
  case NetworkFailure():
    // show no internet banner
  case AuthFailure():
    // redirect to login
  case ValidationFailure(:final errors):
    // show per-field errors
  default:
    // show snackbar with state.failure.message
}
```

---

## License

MIT
