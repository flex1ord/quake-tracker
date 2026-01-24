import 'package:material_ui/material_ui.dart';

/// Секция экрана настроек: приглушённый заголовок и её содержимое.
///
/// Заголовки в одном стиле по всему экрану, поэтому вынесены в отдельный
/// виджет, а не размазаны по `build` страницы.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}
