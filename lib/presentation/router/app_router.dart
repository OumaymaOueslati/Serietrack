import 'package:go_router/go_router.dart';
import '../pages/app_shell.dart';
import '../pages/details_page.dart';
import '../pages/home_page.dart';
import '../pages/library_page.dart';
import '../pages/search_page.dart';
import '../pages/settings_page.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    // StatefulShellRoute : les 4 onglets gardent chacun leur état.
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (c, s) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/search', builder: (c, s) => const SearchPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/library', builder: (c, s) => const LibraryPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
        ]),
      ],
    ),
    // Route paramétrée du cahier. "?from=..." dit d'où l'on vient (pour le Hero).
    GoRoute(
      path: '/details/:id',
      builder: (context, state) => DetailsPage(
        id: state.pathParameters['id'] ?? '',
        scope: state.uri.queryParameters['from'] ?? 'direct',
      ),
    ),
  ],
);
