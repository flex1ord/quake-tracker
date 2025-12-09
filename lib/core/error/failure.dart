/// Доменные и инфраструктурные ошибки уровня слоя данных.
///
/// Наружу (в presentation) отдаём только [Failure] — никаких DioException
/// и SqliteException виджет и кубит видеть не должны.
sealed class Failure {
  const Failure(this.message);

  /// Короткое человекочитаемое описание, годится для показа в UI.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Сеть недоступна, таймаут, обрыв соединения.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Нет соединения с интернетом']);
}

/// Сервер ответил, но не тем, чего мы ждали (5xx, пустое тело, кривой JSON).
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Сервис USGS не ответил']);
}

/// Не смогли разобрать полезную нагрузку.
final class ParseFailure extends Failure {
  const ParseFailure([super.message = 'Не удалось разобрать ответ']);
}

/// Локальный кэш подвёл: файл БД недоступен, запись не прошла.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Локальная база недоступна']);
}

/// Всё остальное, что не удалось разложить по категориям.
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Что-то пошло не так']);
}
