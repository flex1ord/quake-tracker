import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';

/// Что сейчас показывает лента.
///
/// `empty` — не то же самое, что `loaded`: список пуст не из-за ошибки,
/// а потому что под текущий фильтр ничего не попало.
enum QuakeFeedStatus { initial, loading, loaded, empty, failure }

/// Маркер «поле не передано» для [QuakeFeedState.copyWith].
///
/// Нужен, чтобы `copyWith(failure: null)` действительно сбрасывал ошибку,
/// а отсутствие аргумента — сохраняло текущее значение.
const Object _unset = Object();

/// Состояние ленты землетрясений.
///
/// Один класс со статусом вместо иерархии: у ленты общий набор полей
/// (фильтр, список, ошибка), и так проще не терять их при переходах.
class QuakeFeedState extends Equatable {
  /// Полное состояние — используется в кубите.
  const QuakeFeedState({
    required this.status,
    required this.filter,
    this.quakes = const [],
    this.failure,
  });

  /// Стартовое состояние: статус `initial`, пустой фильтр по умолчанию.
  const QuakeFeedState.initial()
    : status = QuakeFeedStatus.initial,
      filter = const QuakeFilter(),
      quakes = const [],
      failure = null;

  final QuakeFeedStatus status;

  /// Текущие условия выборки — источник правды для панели фильтров.
  final QuakeFilter filter;

  /// События, пришедшие из кэша/сети.
  final List<QuakeEarthquake> quakes;

  /// Ненулевой, если последнее обновление не удалось.
  ///
  /// При этом [quakes] могут быть непустыми: тогда это «обновление
  /// не удалось, показываем снэкбар», а не экран ошибки.
  final Failure? failure;

  /// Есть ли что показать в списке.
  bool get hasQuakes => quakes.isNotEmpty;

  /// Копирует состояние, подменяя переданные поля.
  ///
  /// Явно переданный `failure: null` очищает ошибку — это нужно после
  /// успешного обновления и после показа снэкбара.
  QuakeFeedState copyWith({
    QuakeFeedStatus? status,
    QuakeFilter? filter,
    List<QuakeEarthquake>? quakes,
    Object? failure = _unset,
  }) {
    return QuakeFeedState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      quakes: quakes ?? this.quakes,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [status, filter, quakes, failure];
}
