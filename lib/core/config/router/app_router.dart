import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../../features/auth/presentation/screens/login_screen.dart';
import '../../../features/auth/presentation/screens/register_screen.dart';
import '../../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../../features/history/presentation/screens/history_screen.dart';
import '../../../features/profile/presentation/screens/profile_screen.dart';
import '../../../features/splash/presentation/screens/splash_screen.dart';
import '../../../features/translation/presentation/screens/home_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

/// App route names.
class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const history = '/history';
  static const favorites = '/favorites';
  static const profile = '/profile';
}

/// GoRouter configuration with auth redirect.
class AppRouter {
  static GoRouter createRouter(FirebaseAuth auth) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: false,
      redirect: (context, state) {
        final isLoggedIn = auth.currentUser != null;
        final isSplash = state.matchedLocation == AppRoutes.splash;
        final isAuthRoute = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.register ||
            state.matchedLocation == AppRoutes.forgotPassword;

        if (isSplash) return null; // Always allow splash
        if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
        if (isLoggedIn && isAuthRoute) return AppRoutes.home;
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          pageBuilder: (context, state) => _buildPage(
            const SplashScreen(),
            state,
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          pageBuilder: (context, state) => _buildPage(
            const LoginScreen(),
            state,
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: 'register',
          pageBuilder: (context, state) => _buildPage(
            const RegisterScreen(),
            state,
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          name: 'forgotPassword',
          pageBuilder: (context, state) => _buildPage(
            const ForgotPasswordScreen(),
            state,
          ),
        ),
        // Main scaffold with bottom nav
        ShellRoute(
          builder: (context, state, child) => MainScaffold(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              pageBuilder: (context, state) => _noTransitionPage(
                const HomeScreen(),
                state,
              ),
            ),
            GoRoute(
              path: AppRoutes.history,
              name: 'history',
              pageBuilder: (context, state) => _noTransitionPage(
                const HistoryScreen(),
                state,
              ),
            ),
            GoRoute(
              path: AppRoutes.favorites,
              name: 'favorites',
              pageBuilder: (context, state) => _noTransitionPage(
                const FavoritesScreen(),
                state,
              ),
            ),
            GoRoute(
              path: AppRoutes.profile,
              name: 'profile',
              pageBuilder: (context, state) => _noTransitionPage(
                const ProfileScreen(),
                state,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static CustomTransitionPage<void> _buildPage(Widget child, GoRouterState state) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
    );
  }

  static NoTransitionPage<void> _noTransitionPage(Widget child, GoRouterState state) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }
}
