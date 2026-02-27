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
import '../widgets/quake_map_view.dart';

/// Экран карты: тот же кубит ленты, но данные показываем на карте.
///
/// Единственное место, где карта знает про DI: кубит поднимается здесь,
/// а представление ([QuakeMapBody]) собирается из одного состояния.
class QuakeMapPage extends StatelessWidget {
  /// Создаёт страницу; кубит поднимается лениво в [build].
  const QuakeMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuakeFeedCubit>(
      create: (_) => getIt<QuakeFeedCubit>()..start(),
      child: BlocBuilder<QuakeFeedCubit, QuakeFeedState>(
        builder: (context, state) {
          final cubit = context.read<QuakeFeedCubit>();

          return Scaffold(
            appBar: AppBar(
              title: const Text('Карта событий'),
              actions: [
                IconButton(
                  onPressed: cubit.refresh,
                  tooltip: 'Обновить',
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            body: QuakeMapBody(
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
    );
  }
}

/// Чистое представление карты — тестируется без get_it.
///
/// Бизнес-логики здесь нет: состояние приходит готовым, действия — колбэками.
class QuakeMapBody extends StatelessWidget {
  /// Собирает тело экрана из состояния и колбэков.
  const QuakeMapBody({
    required this.state,
    required this.onRefresh,
    required this.onQuakeTap,
    required this.onPeriodSelected,
    required this.onBandSelected,
    required this.onSortSelected,
    required this.onRetry,
    this.showBaseMap = true,
    super.key,
  });

  /// Текущее состояние ленты.
  final QuakeFeedState state;

  /// Обновление данных (кнопка в AppBar и жесты обновления).
  final Future<void> Function() onRefresh;

  /// Тап по эпицентру — обычно навигация на деталку.
  final ValueChanged<QuakeEarthquake> onQuakeTap;

  /// Выбор периода.
  final ValueChanged<QuakePeriod> onPeriodSelected;

  /// Выбор порога магнитуды.
  final ValueChanged<MagnitudeBand> onBandSelected;

  /// Выбор сортировки.
  final ValueChanged<QuakeSort> onSortSelected;

  /// Повтор загрузки с экрана ошибки.
  final VoidCallback onRetry;

  /// false — карта без сетевых тайлов (виджет-тесты).
  final bool showBaseMap;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      QuakeFeedStatus.initial || QuakeFeedStatus.loading =>
        const AppLoadingView(message: 'Загружаем события'),
      QuakeFeedStatus.failure => AppErrorView(
        message: state.failure?.message ?? 'Не удалось загрузить события',
        onRetry: onRetry,
      ),
      QuakeFeedStatus.empty => Column(
        children: [
          _filterBar(),
          const Expanded(
            child: AppEmptyView(
              message: 'Пока нечего показывать на карте',
              hint: 'Обновите ленту или выберите другой период',
            ),
          ),
        ],
      ),
      QuakeFeedStatus.loaded => Column(
        children: [
          _filterBar(),
          Expanded(
            child: QuakeMapView(
              quakes: state.quakes,
              onQuakeTap: onQuakeTap,
              showBaseMap: showBaseMap,
            ),
          ),
        ],
      ),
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
}
