import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/_import.dart';

final class Routes {
  static const String splash = '/splash';
  static const String home = '/';
}

final GoRouter router = GoRouter(
  initialLocation: Routes.splash,
  routes: <RouteBase>[
    GoRoute(
      path: Routes.splash,
      builder: (BuildContext context, GoRouterState state) {
        return AnimatedSplashScreen(onFinished: () => context.go(Routes.home));
      },
    ),
    GoRoute(
      path: Routes.home,
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const AppShell(),
          transitionDuration: const Duration(milliseconds: 450),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
        );
      },
      routes: <RouteBase>[
      ],
    ),
  ],
);
