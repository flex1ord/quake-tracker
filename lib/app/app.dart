import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../features/settings/domain/entities/app_settings.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';

/// Корень приложения: тема, роутер и единственный BlocProvider над всем.
class QuakeTrackerApp extends StatefulWidget {
  const QuakeTrackerApp({super.key});

  @override
  State<QuakeTrackerApp> createState() => _QuakeTrackerAppState();
}

class _QuakeTrackerAppState extends State<QuakeTrackerApp> {
  // Роутер создаём один раз за жизнь приложения: иначе теряется стек.
  final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (_) => getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, AppThemePreference>(
        builder: (context, preference) {
          return MaterialApp.router(
            title: 'Quake Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: switch (preference) {
              AppThemePreference.system => ThemeMode.system,
              AppThemePreference.light => ThemeMode.light,
              AppThemePreference.dark => ThemeMode.dark,
            },
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
