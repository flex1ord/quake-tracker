import 'package:go_router/go_router.dart';

import '../../features/quake_feed/presentation/pages/quake_detail_page.dart';
import '../../features/quake_feed/presentation/pages/quake_feed_page.dart';
import '../../features/quake_feed/presentation/pages/quake_map_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

/// Имена маршрутов держим в одном месте, чтобы не ловить опечатки в строках.
abstract final class AppRoutes {
  static const String feed = 'feed';
  static const String quakeDetail = 'quake-detail';
  static const String map = 'map';
  static const String settings = 'settings';
}

/// Роутер собирается один раз. Экраны сами достают свои кубиты из get_it,
/// поэтому здесь только пути и параметры.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.feed,
        builder: (context, state) => const QuakeFeedPage(),
      ),
      GoRoute(
        path: '/quake/:id',
        name: AppRoutes.quakeDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return QuakeDetailPage(quakeId: id);
        },
      ),
      GoRoute(
        path: '/map',
        name: AppRoutes.map,
        builder: (context, state) => const QuakeMapPage(),
      ),
      GoRoute(
        path: '/settings',
        name: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}
