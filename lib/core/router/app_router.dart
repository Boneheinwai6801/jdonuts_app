import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/presentation/auth_screens.dart';
import 'package:jdonuts_app/features/auth/presentation/onboarding_screen.dart';
import 'package:jdonuts_app/features/auth/presentation/welcome_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_section_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/product_screen.dart';
import 'package:jdonuts_app/features/rewards/presentation/rewards_screen.dart';
import 'package:jdonuts_app/features/settings/presentation/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);
  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final loggedIn = session.loggedIn;
      if (loggedIn == null) return null;
      final path = state.uri.path;
      final protected =
          path == AppRoutes.home ||
          path == AppRoutes.rewards ||
          path == '/settings' ||
          path.startsWith('/catalog/') ||
          path.startsWith('/product/');
      if (!loggedIn && protected) return AppRoutes.onboarding;
      if (loggedIn && path == AppRoutes.onboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.phone,
        pageBuilder: (context, state) =>
            _authPage(context, state, const AuthStepScreen(step: 1)),
      ),
      GoRoute(
        path: AppRoutes.otp,
        pageBuilder: (context, state) =>
            _authPage(context, state, const AuthStepScreen(step: 2)),
      ),
      GoRoute(
        path: AppRoutes.name,
        pageBuilder: (context, state) =>
            _authPage(context, state, const AuthStepScreen(step: 3)),
      ),
      GoRoute(
        path: AppRoutes.dob,
        pageBuilder: (context, state) =>
            _authPage(context, state, const AuthStepScreen(step: 4)),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: AppRoutes.rewards,
        builder: (_, _) => const RewardsScreen(),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: AppRoutes.catalogSection,
        redirect: (_, state) =>
            CatalogSection.fromId(state.pathParameters['section']) == null
            ? AppRoutes.home
            : null,
        builder: (_, state) => CatalogSectionScreen(
          section: CatalogSection.fromId(state.pathParameters['section'])!,
        ),
      ),
      GoRoute(
        path: AppRoutes.product,
        builder: (_, state) => ProductScreen(
          id: state.pathParameters['id']!,
          heroTag: state.extra as String?,
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

CustomTransitionPage<void> _authPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) => CustomTransitionPage<void>(
  key: state.pageKey,
  transitionDuration: AppMotion.resolve(context, AppMotion.medium),
  reverseTransitionDuration: AppMotion.resolve(context, AppMotion.medium),
  child: child,
  transitionsBuilder: (context, animation, secondary, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(.08, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: AppMotion.enter)),
        child: child,
      ),
    );
  },
);
