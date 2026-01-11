import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quake_earthquake.dart';

/// Что показывает экран одного события.
enum QuakeDetailStatus { initial, loading, loaded, failure }

/// Маркер «поле не передано» для [QuakeDetailState.copyWith].
const Object _unset = Object();

/// Состояние деталки: одно событие, загрузка и причина ошибки.
class QuakeDetailState extends Equatable {
  /// Полное состояние — используется в кубите.
  const QuakeDetailState({required this.status, this.quake, this.failure});

  /// Стартовое состояние до первого запроса.
  const QuakeDetailState.initial()
    : status = QuakeDetailStatus.initial,
      quake = null,
      failure = null;

  final QuakeDetailStatus status;

  /// Загруженное событие; `null`, пока его нет.
  final QuakeEarthquake? quake;

  /// Почему не загрузилось — годится для показа пользователю.
  final Failure? failure;

  /// Копирует состояние, подменяя переданные поля.
  ///
  /// Явно переданный `quake: null` или `failure: null` очищает поле —
  /// это удобно при повторной загрузке.
  QuakeDetailState copyWith({
    QuakeDetailStatus? status,
    Object? quake = _unset,
    Object? failure = _unset,
  }) {
    return QuakeDetailState(
      status: status ?? this.status,
      quake: identical(quake, _unset) ? this.quake : quake as QuakeEarthquake?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [status, quake, failure];
}
