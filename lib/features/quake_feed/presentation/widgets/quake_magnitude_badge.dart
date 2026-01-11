import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/quake_earthquake.dart';

/// Цветной бейдж магнитуды: крупная цифра и маленькая подпись `M`.
///
/// Цвет берётся из расширения [QuakeMagnitudeColor] в теме приложения,
/// поэтому бейдж в ленте и в деталке всегда выглядит одинаково.
class QuakeMagnitudeBadge extends StatelessWidget {
  /// Размер бейджа по умолчанию — под строку списка.
  const QuakeMagnitudeBadge({required this.quake, super.key, this.size = 56});

  /// Событие, магнитуду которого показываем.
  final QuakeEarthquake quake;

  /// Сторона квадрата в логических пикселях; шрифты масштабируются от неё.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = quake.magnitudeColor(scheme);
    final foreground = background.computeLuminance() > 0.45
        ? const Color(0xFF1B1B1B)
        : Colors.white;

    final value = quake.magnitude?.toStringAsFixed(1) ?? '—';
    final label = quake.magnitude == null
        ? 'магнитуда неизвестна'
        : 'магнитуда $value';

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.symmetric(
          horizontal: size * 0.1,
          vertical: size * 0.08,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        // FittedBox держит цифру внутри квадрата при любом размере и
        // увеличенном системном шрифте — переполнений не будет.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: foreground,
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Text(
                'M',
                style: TextStyle(
                  color: foreground.withValues(alpha: 0.8),
                  fontSize: size * 0.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
