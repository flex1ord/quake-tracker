import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

/// Прослойка между presentation и datasource.
///
/// Выглядит тонкой, но она нужна: во-первых, это граница слоёв — кубит знает
/// только контракт [SettingsRepository] из domain и не подозревает про Drift;
/// во-вторых, здесь живёт маппинг ошибок — наружу уходят только [Failure],
/// а `CacheException` и прочий SQLite остаются внутри data-слоя.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Stream<AppSettings> watchSettings() {
    return _local.watch().transform(
      StreamTransformer<AppSettings, AppSettings>.fromHandlers(
        handleError: (error, stackTrace, sink) =>
            sink.addError(mapExceptionToFailure(error), stackTrace),
      ),
    );
  }

  @override
  Future<AppSettings> loadSettings() async {
    try {
      return await _local.load();
    } catch (error) {
      throw mapExceptionToFailure(error);
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    try {
      await _local.save(settings);
    } catch (error) {
      throw mapExceptionToFailure(error);
    }
  }
}
