import 'exceptions.dart';
import 'failure.dart';

/// Переводит инфраструктурные исключения в доменные [Failure].
///
/// Репозитории ловят ошибки datasource-ов и бросают наружу уже Failure,
/// чтобы presentation не знал ни про Dio, ни про SQLite.
Failure mapExceptionToFailure(Object error) {
  return switch (error) {
    NetworkException(:final message) => NetworkFailure(message),
    ServerException(:final message) => ServerFailure(message),
    ParseException(:final message) => ParseFailure(message),
    CacheException(:final message) => CacheFailure(message),
    // Если наверх уже прилетел Failure, отдаём его как есть.
    Failure() => error,
    _ => UnknownFailure(error.toString()),
  };
}
