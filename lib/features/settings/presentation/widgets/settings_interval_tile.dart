import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_settings.dart';

/// Строка выбора интервала фоновой синхронизации.
///
/// Пять вариантов в `SegmentedButton` на узком телефоне расползаются, поэтому
/// здесь компактный выпадающий список: подпись слева, значение справа.
class SettingsIntervalTile extends StatelessWidget {
  const SettingsIntervalTile({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Duration value;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Интервал обновления'),
      subtitle: const Text('Как часто приложение ходит за данными в фоне'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<Duration>(
          value: value,
          onChanged: (interval) {
            if (interval != null) onChanged(interval);
          },
          items: [
            for (final interval in _options)
              DropdownMenuItem<Duration>(
                value: interval,
                child: Text(formatPollInterval(interval)),
              ),
          ],
        ),
      ),
    );
  }

  /// `DropdownButton` падает, когда `value` нет среди `items`, а в базе мог
  /// остаться нестандартный интервал — поэтому добавляем его в список сами.
  List<Duration> get _options {
    if (AppSettings.pollIntervalOptions.contains(value)) {
      return AppSettings.pollIntervalOptions;
    }

    return <Duration>[...AppSettings.pollIntervalOptions, value]
      ..sort((a, b) => a.compareTo(b));
  }
}

/// Человеческая подпись интервала: «15 мин», «1 ч», «3 ч», «6 ч».
String formatPollInterval(Duration interval) {
  final minutes = interval.inMinutes;
  if (minutes < Duration.minutesPerHour) return '$minutes мин';

  final hours = interval.inHours;
  final rest = minutes - hours * Duration.minutesPerHour;
  return rest == 0 ? '$hours ч' : '$hours ч $rest мин';
}
