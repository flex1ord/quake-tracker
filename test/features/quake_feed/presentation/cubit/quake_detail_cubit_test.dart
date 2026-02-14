import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/domain/repositories/quake_repository.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_detail_cubit.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_detail_state.dart';

import '../../fixtures/quake_fixtures.dart';

class MockQuakeRepository extends Mock implements QuakeRepository {}

void main() {
  late MockQuakeRepository repository;

  final quake = makeQuake();

  setUp(() {
    repository = MockQuakeRepository();
  });

  blocTest<QuakeDetailCubit, QuakeDetailState>(
    'load загружает событие и обрезает пробелы в id',
    build: () {
      when(() => repository.quakeById('nc75310267'))
          .thenAnswer((_) async => quake);
      return QuakeDetailCubit(repository, quakeId: ' nc75310267 ');
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const QuakeDetailState(status: QuakeDetailStatus.loading),
      QuakeDetailState(status: QuakeDetailStatus.loaded, quake: quake),
    ],
    verify: (_) {
      verify(() => repository.quakeById('nc75310267')).called(1);
    },
  );

  blocTest<QuakeDetailCubit, QuakeDetailState>(
    'ошибка репозитория переводит экран в failure',
    build: () {
      when(() => repository.quakeById('nc75310267'))
          .thenThrow(const NetworkFailure('Нет сети'));
      return QuakeDetailCubit(repository, quakeId: 'nc75310267');
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const QuakeDetailState(status: QuakeDetailStatus.loading),
      const QuakeDetailState(
        status: QuakeDetailStatus.failure,
        failure: NetworkFailure('Нет сети'),
      ),
    ],
  );

  blocTest<QuakeDetailCubit, QuakeDetailState>(
    'неожиданное исключение репозитория прячется за UnknownFailure',
    build: () {
      when(() => repository.quakeById('nc75310267'))
          .thenThrow(StateError('что-то сломалось'));
      return QuakeDetailCubit(repository, quakeId: 'nc75310267');
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const QuakeDetailState(status: QuakeDetailStatus.loading),
      const QuakeDetailState(
        status: QuakeDetailStatus.failure,
        failure: UnknownFailure(),
      ),
    ],
  );

  blocTest<QuakeDetailCubit, QuakeDetailState>(
    'пустой quakeId сразу даёт failure без запроса в репозиторий',
    build: () => QuakeDetailCubit(repository, quakeId: '   '),
    act: (cubit) => cubit.load(),
    expect: () => [
      const QuakeDetailState(
        status: QuakeDetailStatus.failure,
        failure: UnknownFailure('Не указан идентификатор события'),
      ),
    ],
    verify: (_) {
      verifyNever(() => repository.quakeById(any()));
    },
  );
}
