import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import 'placeholder_screen.dart';
import 'routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);
  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final loggedIn = session.loggedIn;
      if (loggedIn == null) return null;
      final path = state.uri.path;
      final protected = path == AppRoutes.home || path == AppRoutes.rewards ||
          path.startsWith('/product/');
      if (!loggedIn && protected) return AppRoutes.onboarding;
      if (loggedIn && !protected && path != AppRoutes.welcome) return AppRoutes.home;
      return null;
    },
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const PlaceholderScreen('Onboarding'),
      ),
      GoRoute(
        path: AppRoutes.phone,
        builder: (_, __) => const PlaceholderScreen('Phone'),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, __) => const PlaceholderScreen('OTP'),
      ),
      GoRoute(
        path: AppRoutes.name,
        builder: (_, __) => const PlaceholderScreen('Name'),
      ),
      GoRoute(
        path: AppRoutes.dob,
        builder: (_, __) => const PlaceholderScreen('Date of birth'),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const PlaceholderScreen('Welcome'),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const PlaceholderScreen('Home'),
      ),
      GoRoute(
        path: AppRoutes.rewards,
        builder: (_, __) => const PlaceholderScreen('Rewards'),
      ),
      GoRoute(
        path: AppRoutes.product,
        builder: (_, state) =>
            PlaceholderScreen('Product ${state.pathParameters['id']}'),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
