import 'package:material_ui/material_ui.dart';

import '../../domain/entities/quake_filter.dart';

/// Панель фильтров ленты: период, порог магнитуды и сортировка.
///
/// Оба ряда чипов скроллятся горизонтально, поэтому панель не ломается
/// на узких экранах и при крупном системном шрифте.
class QuakeFilterBar extends StatelessWidget {
  /// Панель полностью управляемая: значения приходят из состояния кубита.
  const QuakeFilterBar({
    required this.filter,
    required this.onPeriodSelected,
    required this.onBandSelected,
    required this.onSortSelected,
    super.key,
  });

  /// Текущий фильтр — по нему отмечаем выбранные чипы.
  final QuakeFilter filter;

  /// Выбран новый период.
  final ValueChanged<QuakePeriod> onPeriodSelected;

  /// Выбран новый порог магнитуды.
  final ValueChanged<MagnitudeBand> onBandSelected;

  /// Выбран новый порядок сортировки.
  final ValueChanged<QuakeSort> onSortSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChipsRow(
            children: [
              for (final period in QuakePeriod.values)
                _FilterChip(
                  label: period.label,
                  selected: filter.period == period,
                  onSelected: () => onPeriodSelected(period),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ChipsRow(
                  children: [
                    for (final band in MagnitudeBand.values)
                      _FilterChip(
                        label: band.label,
                        selected: filter.band == band,
                        onSelected: () => onBandSelected(band),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<QuakeSort>(
                initialValue: filter.sort,
                onSelected: onSortSelected,
                tooltip: 'Сортировка',
                icon: const Icon(Icons.sort_rounded),
                itemBuilder: (context) => [
                  for (final sort in QuakeSort.values)
                    PopupMenuItem<QuakeSort>(
                      value: sort,
                      child: Text(sort.label),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Горизонтальный скролл для ряда чипов.
class _ChipsRow extends StatelessWidget {
  const _ChipsRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            children[index],
          ],
        ],
      ),
    );
  }
}

/// Компактный чип-фильтр с единым видом в обоих рядах.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
