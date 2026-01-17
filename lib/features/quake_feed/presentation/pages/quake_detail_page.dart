import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/extensions/date_time_x.dart';
import '../../../../shared/widgets/state_views.dart';
import '../cubit/quake_detail_cubit.dart';
import '../cubit/quake_detail_state.dart';
import '../widgets/quake_magnitude_badge.dart';

/// Экран одного землетрясения.
///
/// Кубит создаётся под конкретный [quakeId] и сразу начинает загрузку.
class QuakeDetailPage extends StatelessWidget {
  /// Создаёт страницу для события с идентификатором [quakeId].
  const QuakeDetailPage({required this.quakeId, super.key});

  /// Идентификатор события USGS.
  final String quakeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuakeDetailCubit>(
      create: (_) => getIt<QuakeDetailCubit>(param1: quakeId)..load(),
      child: BlocBuilder<QuakeDetailCubit, QuakeDetailState>(
        builder: (context, state) {
          final place = state.quake?.place;
          final title = (place == null || place.isEmpty) ? 'Событие' : place;

          return Scaffold(
            appBar: AppBar(
              title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            body: QuakeDetailBody(
              state: state,
              onRetry: context.read<QuakeDetailCubit>().load,
            ),
          );
        },
      ),
    );
  }
}

/// Чистое представление деталки: только [state] и колбэк повтора.
class QuakeDetailBody extends StatelessWidget {
  /// Собирает тело экрана из состояния и колбэка.
  const QuakeDetailBody({
    required this.state,
    required this.onRetry,
    super.key,
  });

  /// Текущее состояние деталки.
  final QuakeDetailState state;

  /// Повтор загрузки с экрана ошибки.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      QuakeDetailStatus.initial || QuakeDetailStatus.loading =>
        const AppLoadingView(message: 'Загружаем событие'),
      QuakeDetailStatus.failure => AppErrorView(
        message: state.failure?.message ?? 'Не удалось загрузить событие',
        onRetry: onRetry,
      ),
      QuakeDetailStatus.loaded => _loadedView(context),
    };
  }

  /// Карточка события; пустые поля не показываем вовсе.
  Widget _loadedView(BuildContext context) {
    final quake = state.quake;
    if (quake == null) {
      return AppErrorView(message: 'Событие не найдено', onRetry: onRetry);
    }

    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final outline = theme.colorScheme.outline;
    final alertLabel = _alertLabel(quake.alert);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    QuakeMagnitudeBadge(quake: quake, size: 76),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(quake.place, style: textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Text(
                            quake.time.shortStamp(),
                            style: textTheme.bodyMedium?.copyWith(
                              color: outline,
                            ),
                          ),
                          if (quake.magType != null &&
                              quake.magType!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Тип магнитуды: ${quake.magType}',
                              style: textTheme.bodySmall?.copyWith(
                                color: outline,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Координаты',
                  value:
                      '${quake.latitude.toStringAsFixed(4)}, '
                      '${quake.longitude.toStringAsFixed(4)}',
                ),
                _DetailRow(
                  label: 'Глубина',
                  value: '${quake.depthKm.toStringAsFixed(1)} км',
                ),
                if (quake.felt != null)
                  _DetailRow(label: 'Ощутили', value: '${quake.felt} чел.'),
                if (quake.cdi != null)
                  _DetailRow(
                    label: 'CDI',
                    value: quake.cdi!.toStringAsFixed(1),
                  ),
                if (quake.mmi != null)
                  _DetailRow(
                    label: 'MMI',
                    value: quake.mmi!.toStringAsFixed(1),
                  ),
                if (alertLabel != null)
                  _DetailRow(label: 'PAGER', value: alertLabel),
                if (quake.tsunami != null)
                  _DetailRow(
                    label: 'Цунами',
                    value: quake.tsunami! ? 'да' : 'нет',
                  ),
                if (quake.significance != null)
                  _DetailRow(
                    label: 'Значимость',
                    value: '${quake.significance}',
                  ),
                if (quake.status != null && quake.status!.isNotEmpty)
                  _DetailRow(label: 'Статус', value: quake.status!),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// PAGER-уровень по-русски; неизвестный отдаём как есть.
  String? _alertLabel(String? alert) => switch (alert) {
    null => null,
    'green' => 'зелёный',
    'yellow' => 'жёлтый',
    'orange' => 'оранжевый',
    'red' => 'красный',
    final other when other.isNotEmpty => other,
    _ => null,
  };
}

/// Строка «подпись — значение» в карточке события.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
