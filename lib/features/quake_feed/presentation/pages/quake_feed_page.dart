import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';
import '../cubit/quake_feed_cubit.dart';
import '../cubit/quake_feed_state.dart';
import '../widgets/quake_filter_bar.dart';
import '../widgets/quake_tile.dart';

/// Экран ленты землетрясений.
///
/// Единственное место, где лента знает про DI: кубит создаётся здесь,
/// а представление ([QuakeFeedBody]) собирается из одного состояния.
class QuakeFeedPage extends StatelessWidget {
  /// Создаёт страницу; кубит поднимается лениво в [build].
  const QuakeFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuakeFeedCubit>(
      create: (_) => getIt<QuakeFeedCubit>()..start(),
      child: _ResumeRefresh(
        child: BlocListener<QuakeFeedCubit, QuakeFeedState>(
          // Снэкбар нужен только когда список уже на экране и обновление
          // сорвалось. Если данных нет, ошибку показывает сам экран, и его
          // сообщение после показа снэкбара терять нельзя.
          listenWhen: (_, current) =>
              current.failure != null &&
              current.status != QuakeFeedStatus.failure,
          listener: (context, state) {
            final failure = state.failure;
            if (failure == null) return;

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failure.message)));
            context.read<QuakeFeedCubit>().dismissFailure();
          },
          child: BlocBuilder<QuakeFeedCubit, QuakeFeedState>(
            builder: (context, state) {
              final cubit = context.read<QuakeFeedCubit>();

              return Scaffold(
                appBar: AppBar(
                  title: const Text('Землетрясения'),
                  actions: [
                    IconButton(
                      onPressed: cubit.refresh,
                      tooltip: 'Обновить',
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    IconButton(
                      onPressed: () => context.push('/map'),
                      tooltip: 'Карта эпицентров',
                      icon: const Icon(Icons.public_rounded),
                    ),
                    IconButton(
                      onPressed: () => context.push('/settings'),
                      tooltip: 'Настройки',
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                body: QuakeFeedBody(
                  state: state,
                  onRefresh: cubit.refresh,
                  onQuakeTap: (quake) => context.push('/quake/${quake.id}'),
                  onPeriodSelected: cubit.selectPeriod,
                  onBandSelected: cubit.selectBand,
                  onSortSelected: cubit.selectSort,
                  onRetry: cubit.refresh,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Перечитывает ленту, когда приложение возвращается на передний план.
///
/// Фоновый изолят пишет в ту же БД, но drift-стрим UI о чужих записях не
/// знает (это отдельное соединение). Без перечитывания после фонового синка
/// пользователь видел бы устаревший список до ручного pull-to-refresh.
class _ResumeRefresh extends StatefulWidget {
  const _ResumeRefresh({required this.child});

  final Widget child;

  @override
  State<_ResumeRefresh> createState() => _ResumeRefreshState();
}

class _ResumeRefreshState extends State<_ResumeRefresh> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(context.read<QuakeFeedCubit>().refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Чистое представление ленты: собирается из [state] без get_it.
///
/// Все действия приходят колбэками — поэтому экран тестируется
/// виджет-тестом без поднятия DI-контейнера.
class QuakeFeedBody extends StatelessWidget {
  /// Собирает тело экрана из состояния и колбэков.
  const QuakeFeedBody({
    required this.state,
    required this.onRefresh,
    required this.onQuakeTap,
    required this.onPeriodSelected,
    required this.onBandSelected,
    required this.onSortSelected,
    required this.onRetry,
    super.key,
  });

  /// Текущее состояние ленты.
  final QuakeFeedState state;

  /// Pull-to-refresh и кнопка «Обновить» в AppBar.
  final Future<void> Function() onRefresh;

  /// Тап по событию — обычно навигация на деталку.
  final ValueChanged<QuakeEarthquake> onQuakeTap;

  /// Выбор периода.
  final ValueChanged<QuakePeriod> onPeriodSelected;

  /// Выбор порога магнитуды.
  final ValueChanged<MagnitudeBand> onBandSelected;

  /// Выбор сортировки.
  final ValueChanged<QuakeSort> onSortSelected;

  /// Повтор загрузки с экрана ошибки.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      QuakeFeedStatus.initial || QuakeFeedStatus.loading =>
        const AppLoadingView(message: 'Загружаем события'),
      QuakeFeedStatus.failure => AppErrorView(
        message: state.failure?.message ?? 'Не удалось загрузить ленту',
        onRetry: onRetry,
      ),
      QuakeFeedStatus.empty => Column(
        children: [
          _filterBar(),
          const Expanded(
            child: AppEmptyView(
              message: 'Событий не нашлось',
              hint: 'Попробуйте другой период или снизьте порог магнитуды',
            ),
          ),
        ],
      ),
      QuakeFeedStatus.loaded => _loadedView(),
    };
  }

  /// Панель фильтров — общая для готового и пустого состояний.
  Widget _filterBar() {
    return QuakeFilterBar(
      filter: state.filter,
      onPeriodSelected: onPeriodSelected,
      onBandSelected: onBandSelected,
      onSortSelected: onSortSelected,
    );
  }

  /// Готовый список с возможностью обновления жестом.
  Widget _loadedView() {
    return Column(
      children: [
        _filterBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              // Иначе жест обновления не сработает на коротком списке.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: state.quakes.length,
              itemBuilder: (context, index) {
                final quake = state.quakes[index];
                return QuakeTile(quake: quake, onTap: () => onQuakeTap(quake));
              },
              separatorBuilder: (context, index) => const SizedBox(height: 10),
            ),
          ),
        ),
      ],
    );
  }
}
