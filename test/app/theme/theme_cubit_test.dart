import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quake_tracker/app/theme/theme_cubit.dart';
import 'package:quake_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:quake_tracker/features/settings/domain/repositories/settings_repository.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late StreamController<AppSettings> controller;
  late MockSettingsRepository repository;
  late ThemeCubit cubit;

  setUp(() {
    // Управляемый стрим: тест сам решает, когда «репозиторий» пришлёт новое.
    controller = StreamController<AppSettings>();
    repository = MockSettingsRepository();
    when(() => repository.watchSettings()).thenAnswer((_) => controller.stream);

    cubit = ThemeCubit(repository);

    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
      if (!controller.isClosed) await controller.close();
    });
  });

  test('начальная тема — системная, подписка одна', () {
    expect(cubit.state, AppThemePreference.system);
    verify(() => repository.watchSettings()).called(1);
  });

  test('тема обновляется, когда её эмитит репозиторий', () async {
    final emissions = expectLater(
      cubit.stream,
      emitsInOrder([
        AppThemePreference.dark,
        AppThemePreference.light,
        AppThemePreference.system,
      ]),
    );

    controller.add(
      AppSettings.defaults.copyWith(theme: AppThemePreference.dark),
    );
    await pumpEventQueue();
    expect(cubit.state, AppThemePreference.dark);

    controller.add(
      AppSettings.defaults.copyWith(theme: AppThemePreference.light),
    );
    await pumpEventQueue();
    expect(cubit.state, AppThemePreference.light);

    controller.add(
      AppSettings.defaults.copyWith(theme: AppThemePreference.system),
    );
    await pumpEventQueue();
    expect(cubit.state, AppThemePreference.system);

    await emissions;
  });

  test('close отменяет подписку на репозиторий', () async {
    expect(controller.hasListener, isTrue);

    await cubit.close();

    expect(cubit.isClosed, isTrue);
    expect(controller.hasListener, isFalse);

    // Событие после закрытия никого не дёргает и не падает.
    controller.add(
      AppSettings.defaults.copyWith(theme: AppThemePreference.dark),
    );
    await pumpEventQueue();

    expect(cubit.isClosed, isTrue);
  });
}
