import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/repositories/quake_repository.dart';
import 'quake_detail_state.dart';

/// Загружает одно событие по идентификатору.
///
/// Кубит одноразовый: экран создаёт его под конкретный `quakeId`,
/// поэтому id приходит в конструкторе, а не в методе загрузки.
class QuakeDetailCubit extends Cubit<QuakeDetailState> {
  /// Создаёт кубит над репозиторием для события [quakeId].
  QuakeDetailCubit(this._repository, {required this.quakeId})
    : super(const QuakeDetailState.initial());

  final QuakeRepository _repository;

  /// Идентификатор события USGS.
  final String quakeId;

  /// Грузит событие: кэш, при промахе — сеть.
  Future<void> load() async {
    final id = quakeId.trim();
    if (id.isEmpty) {
      emit(
        const QuakeDetailState(
          status: QuakeDetailStatus.failure,
          failure: UnknownFailure('Не указан идентификатор события'),
        ),
      );
      return;
    }

    emit(const QuakeDetailState(status: QuakeDetailStatus.loading));

    try {
      final quake = await _repository.quakeById(id);
      if (isClosed) return;
      emit(QuakeDetailState(status: QuakeDetailStatus.loaded, quake: quake));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuakeDetailState(status: QuakeDetailStatus.failure, failure: failure),
      );
    } catch (_) {
      // Контракт репозитория — только Failure, но экран не должен падать.
      if (isClosed) return;
      emit(
        const QuakeDetailState(
          status: QuakeDetailStatus.failure,
          failure: UnknownFailure(),
        ),
      );
    }
  }
}
