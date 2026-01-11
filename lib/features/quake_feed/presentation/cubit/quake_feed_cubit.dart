import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';
import '../../domain/repositories/quake_repository.dart';
import 'quake_feed_state.dart';

/// Логика ленты: подписка на кэш, обновление из сети, смена фильтра.
///
/// Кубит знает только про [QuakeRepository] из домена — конкретную
/// реализацию ему подсовывает DI.
class QuakeFeedCubit extends Cubit<QuakeFeedState> {
  /// Создаёт кубит над репозиторием; работу начинает [start].
  QuakeFeedCubit(this._repository) : super(const QuakeFeedState.initial());

  final QuakeRepository _repository;

  StreamSubscription<List<QuakeEarthquake>>? _subscription;

  /// Номер текущей подписки. Смена фильтра переподписывается без `await`,
  /// поэтому события/ошибки старого потока могут прийти уже после того, как
  /// актуальным стал другой фильтр. Такие события отбрасываем по поколению.
  int _generation = 0;

  /// Прошла ли хотя бы одна успешная синхронизация. Нужна, чтобы отличить
  /// «кэш пуст» от «кэш ещё не ответил».
  bool _synced = false;

  /// Поток кэша вообще что-нибудь прислал с момента последней подписки.
  ///
  /// Без этого флага успешный синк на старте показывал бы «событий нет»,
  /// хотя drift просто ещё не успел отдать первую пачку.
  bool _cacheAnswered = false;

  /// Открывает ленту: показывает загрузку, подписывается на кэш и
  /// запускает первое обновление из сети.
  Future<void> start() async {
    emit(state.copyWith(status: QuakeFeedStatus.loading, failure: null));
    _subscribe();
    await refresh();
  }

  /// Тянет свежую сводку. Не мигает загрузкой поверх уже показанного списка:
  /// при ошибке с данными просто кладём [QuakeFeedState.failure].
  Future<void> refresh() async {
    try {
      await _repository.syncFeed(state.filter);
      if (isClosed) return;
      _emitAfterSync();
    } on Failure catch (failure) {
      if (isClosed) return;
      _emitAfterSync(failure: failure);
    } catch (_) {
      // Репозиторий обещает бросать только Failure, но UI не должен
      // падать, если контракт где-то протёк.
      if (isClosed) return;
      _emitAfterSync(failure: const UnknownFailure());
    }
  }

  /// Меняет период и перечитывает ленту под новый фильтр.
  void selectPeriod(QuakePeriod period) {
    if (period == state.filter.period) return;
    _applyFilter(state.filter.copyWith(period: period));
  }

  /// Меняет порог магнитуды.
  void selectBand(MagnitudeBand band) {
    if (band == state.filter.band) return;
    _applyFilter(state.filter.copyWith(band: band));
  }

  /// Меняет сортировку.
  void selectSort(QuakeSort sort) {
    if (sort == state.filter.sort) return;
    _applyFilter(state.filter.copyWith(sort: sort));
  }

  /// Сбрасывает ошибку после показа снэкбара.
  void dismissFailure() {
    if (state.failure == null) return;
    emit(state.copyWith(failure: null));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    await super.close();
  }

  /// Подписывается заново: фильтр изменился — нужен другой поток кэша.
  void _subscribe() {
    final generation = ++_generation;
    // Новая подписка — новый поток: ждём от него первую пачку заново.
    _cacheAnswered = false;
    unawaited(_subscription?.cancel());
    _subscription = _repository
        .watchQuakes(state.filter)
        .listen(
          (quakes) => _onQuakes(generation, quakes),
          onError: (Object error, StackTrace stackTrace) =>
              _onStreamError(generation, error, stackTrace),
          onDone: () => _onStreamDone(generation),
        );
  }

  /// Событие устарело: кубит закрыт или подписка уже не та.
  ///
  /// Переподписка идёт без `await`, поэтому хвост старого потока может
  /// прилететь после смены фильтра — такие события отбрасываем.
  bool _isStale(int generation) => isClosed || generation != _generation;

  /// Поток закрылся, ничего не прислав: без этого экран остался бы навсегда
  /// на «Загружаем события». Такого с drift не бывает, но залипший спиннер
  /// хуже честного пустого состояния.
  void _onStreamDone(int generation) {
    if (_isStale(generation)) return;
    if (state.hasQuakes || state.status != QuakeFeedStatus.loading) return;
    emit(state.copyWith(status: QuakeFeedStatus.empty));
  }

  void _onQuakes(int generation, List<QuakeEarthquake> quakes) {
    if (_isStale(generation)) return;
    _cacheAnswered = true;

    if (quakes.isNotEmpty) {
      emit(state.copyWith(status: QuakeFeedStatus.loaded, quakes: quakes));
      return;
    }

    // Экран ошибки не затираем: пустой ответ кэша не отменяет то, что
    // последнее обновление не удалось.
    if (state.status == QuakeFeedStatus.failure) return;

    // Синк ещё идёт — не спешим с «событий нет», возможно, они просто
    // доедут из сети и попадут в кэш.
    if (state.status == QuakeFeedStatus.loading && !_synced) return;

    emit(state.copyWith(status: QuakeFeedStatus.empty, quakes: quakes));
  }

  void _onStreamError(int generation, Object error, StackTrace stackTrace) {
    if (_isStale(generation)) return;
    emit(
      state.copyWith(
        status: state.hasQuakes
            ? QuakeFeedStatus.loaded
            : QuakeFeedStatus.failure,
        failure: error is Failure ? error : const UnknownFailure(),
      ),
    );
  }

  /// Применяет фильтр, переподписывается и обновляет данные.
  void _applyFilter(QuakeFilter filter) {
    emit(state.copyWith(filter: filter));
    _subscribe();
    unawaited(refresh());
  }

  /// Итог синхронизации: [failure] == null — успех, иначе причина.
  ///
  /// Безопасно вызывается и после успеха, и после ошибки: при пустом кэше
  /// ошибка означает экран ошибки, при непустом — только снэкбар.
  void _emitAfterSync({Failure? failure}) {
    final failed = failure != null;
    final hasQuakes = state.hasQuakes;

    if (!failed) _synced = true;

    final status = switch ((failed, hasQuakes)) {
      (true, true) => QuakeFeedStatus.loaded,
      (true, false) => QuakeFeedStatus.failure,
      (false, true) => QuakeFeedStatus.loaded,
      // Синк отработал, кэш пуст и уже успел об этом сказать — значит под
      // фильтр действительно ничего не попало. Если кэш ещё молчит,
      // оставляем загрузку: первую пачку из drift покажем как обычно.
      (false, false) => _cacheAnswered ? QuakeFeedStatus.empty : state.status,
    };

    emit(state.copyWith(status: status, failure: failure));
  }
}
