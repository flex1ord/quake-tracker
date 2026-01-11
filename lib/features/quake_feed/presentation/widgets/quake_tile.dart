import 'package:material_ui/material_ui.dart';

import '../../../../shared/extensions/date_time_x.dart';
import '../../domain/entities/quake_earthquake.dart';
import 'quake_magnitude_badge.dart';

/// Строка ленты: бейдж магнитуды, место, время и второстепенные метки.
class QuakeTile extends StatelessWidget {
  /// Собирает тайл из готовой сущности; вся логика — снаружи, в кубите.
  const QuakeTile({required this.quake, required this.onTap, super.key});

  /// Событие, которое показываем.
  final QuakeEarthquake quake;

  /// Открыть деталку события.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              QuakeMagnitudeBadge(quake: quake),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quake.place,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quake.time.relativeTo(DateTime.now()),
                      style: textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _QuakeMetaLine(quake: quake),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Вторая строка тайла: глубина, уровень тревоги и признак цунами.
class _QuakeMetaLine extends StatelessWidget {
  const _QuakeMetaLine({required this.quake});

  final QuakeEarthquake quake;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final alertColor = _alertColor(quake.alert);

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${quake.depthKm.toStringAsFixed(1)} км', style: small),
        if (alertColor != null)
          Tooltip(
            message: 'Уровень тревоги: ${quake.alert}',
            child: Semantics(
              label: 'уровень тревоги ${quake.alert}',
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: alertColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        if (quake.tsunami ?? false)
          Tooltip(
            message: 'Событие вызвало цунами',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.waves_rounded,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 2),
                Text('цунами', style: small),
              ],
            ),
          ),
      ],
    );
  }

  /// PAGER-уровень USGS в цвет: остальное игнорируем.
  Color? _alertColor(String? alert) => switch (alert) {
    'green' => const Color(0xFF2E7D32),
    'yellow' => const Color(0xFFF9A825),
    'orange' => const Color(0xFFEF6C00),
    'red' => const Color(0xFFC62828),
    _ => null,
  };
}
