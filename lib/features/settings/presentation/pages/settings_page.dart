import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/settings_interval_tile.dart';
import '../widgets/settings_section.dart';

/// Экран настроек: сам собирает кубит из `get_it` и раздаёт колбэки вниз.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (_) => getIt<SettingsCubit>()..start(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Настройки')),
        body: BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) =>
              previous.failure != current.failure && current.failure != null,
          listener: (context, state) {
            final failure = state.failure;
            if (failure == null) return;

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failure.message)));
          },
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              final cubit = context.read<SettingsCubit>();

              return SettingsBody(
                state: state,
                onAlertsEnabledChanged: cubit.setAlertsEnabled,
                onAlertMagnitudeChanged: cubit.setAlertMagnitude,
                onPollIntervalChanged: cubit.setPollInterval,
                onThemeChanged: cubit.setTheme,
                onRetry: cubit.start,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Содержимое экрана без привязки к кубиту.
///
/// Всё приходит параметрами, поэтому тело можно проверять виджет-тестами
/// на любом состоянии, не поднимая DI и не открывая базу.
class SettingsBody extends StatelessWidget {
  const SettingsBody({
    required this.state,
    required this.onAlertsEnabledChanged,
    required this.onAlertMagnitudeChanged,
    required this.onPollIntervalChanged,
    required this.onThemeChanged,
    required this.onRetry,
    super.key,
  });

  final SettingsState state;
  final ValueChanged<bool> onAlertsEnabledChanged;
  final ValueChanged<double> onAlertMagnitudeChanged;
  final ValueChanged<Duration> onPollIntervalChanged;
  final ValueChanged<AppThemePreference> onThemeChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      SettingsStatus.initial || SettingsStatus.loading => const AppLoadingView(
        message: 'Загружаем настройки',
      ),
      SettingsStatus.failure => AppErrorView(
        message: state.failure?.message ?? 'Не удалось загрузить настройки',
        onRetry: onRetry,
      ),
      SettingsStatus.loaded => ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _NotificationsSection(
            settings: state.settings,
            onAlertsEnabledChanged: onAlertsEnabledChanged,
            onAlertMagnitudeChanged: onAlertMagnitudeChanged,
          ),
          const Divider(height: 1),
          SettingsSection(
            title: 'Фоновая синхронизация',
            children: [
              SettingsIntervalTile(
                value: state.settings.pollInterval,
                onChanged: onPollIntervalChanged,
              ),
            ],
          ),
          const Divider(height: 1),
          SettingsSection(
            title: 'Оформление',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                // Три русских подписи в ряд не влезают на узком экране и при
                // крупном системном шрифте — пусть сегменты ужимаются, чем
                // ловить RenderFlex overflow.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<AppThemePreference>(
                    segments: [
                      for (final preference in AppThemePreference.values)
                        ButtonSegment<AppThemePreference>(
                          value: preference,
                          label: Text(preference.label),
                        ),
                    ],
                    selected: <AppThemePreference>{state.settings.theme},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) {
                      if (selection.isEmpty) return;
                      onThemeChanged(selection.first);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    };
  }
}

/// Секция уведомлений: переключатель и порог магнитуды под ним.
class _NotificationsSection extends StatelessWidget {
  const _NotificationsSection({
    required this.settings,
    required this.onAlertsEnabledChanged,
    required this.onAlertMagnitudeChanged,
  });

  final AppSettings settings;
  final ValueChanged<bool> onAlertsEnabledChanged;
  final ValueChanged<double> onAlertMagnitudeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Слайдер не должен уехать за границы, даже если в базе лежит дичь.
    final magnitude = settings.alertMinMagnitude
        .clamp(AppSettings.minAlertMagnitude, AppSettings.maxAlertMagnitude)
        .toDouble();

    return SettingsSection(
      title: 'Уведомления',
      children: [
        SwitchListTile(
          value: settings.alertsEnabled,
          onChanged: onAlertsEnabledChanged,
          title: const Text('Оповещать о сильных событиях'),
          subtitle: const Text('Пуш о землетрясениях выше порога'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Порог M${magnitude.toStringAsFixed(1)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: settings.alertsEnabled
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.outline,
                ),
              ),
              Slider(
                value: magnitude,
                min: AppSettings.minAlertMagnitude,
                max: AppSettings.maxAlertMagnitude,
                divisions: 16,
                label: 'M${magnitude.toStringAsFixed(1)}',
                // Выключенные уведомления делают порог бессмысленным.
                onChanged: settings.alertsEnabled
                    ? onAlertMagnitudeChanged
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
