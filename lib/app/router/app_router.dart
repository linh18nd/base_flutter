import 'package:base_flutter/app/di/injection.dart';
import 'package:base_flutter/app/router/main_shell.dart';
import 'package:base_flutter/app/router/not_found_page.dart';
import 'package:base_flutter/app/router/routes.dart';
import 'package:base_flutter/core/auth/auth_session.dart';
import 'package:base_flutter/features/notifications/presentation/pages/notifications_page.dart';
import 'package:base_flutter/features/posts/presentation/bloc/post_search_bloc.dart';
import 'package:base_flutter/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:base_flutter/features/posts/presentation/pages/post_search_page.dart';
import 'package:base_flutter/features/posts/presentation/pages/posts_page.dart';
import 'package:base_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Screen-scoped blocs/cubits are created here, next to their route, so pages
/// stay free of the service locator.
///
/// [authSession] re-runs [_redirect] whenever the user signs in or out, or
/// the session expires (401).
GoRouter createRouter({required AuthSession authSession}) => GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.home,
  refreshListenable: authSession,
  redirect: (_, state) => _redirect(authSession, state),
  errorBuilder: (_, _) => const NotFoundPage(),
  routes: [
    GoRoute(path: Routes.root, redirect: (_, _) => Routes.home),
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, _) => BlocProvider(
                create: (_) => getIt<PostsCubit>(),
                child: const PostsPage(),
              ),
              routes: [
                GoRoute(
                  path: Routes.searchSegment,
                  // Full screen, above the bottom navigation bar.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (_, _) => BlocProvider(
                    create: (_) => getIt<PostSearchBloc>(),
                    child: const PostSearchPage(),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.notifications,
              builder: (_, _) => const NotificationsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (_, _) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Guards routes that need a signed-in user.
///
/// Every route is public for now: the template has no sign-in screen. When
/// the app gets one, add `Routes.login` and its route, then here:
/// - return `Routes.login` for a protected location while
///   `!authSession.isAuthenticated` (this also handles an expired session,
///   since a 401 calls `AuthSession.expire`);
/// - return `Routes.home` when a signed-in user lands on `Routes.login`.
String? _redirect(AuthSession authSession, GoRouterState state) => null;
