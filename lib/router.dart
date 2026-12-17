import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/booking.dart';
import 'state/auth_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/map_screen.dart';
import 'screens/shop_detail_screen.dart';
import 'screens/parts_screen.dart';
import 'screens/part_detail_screen.dart';
import 'screens/services_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/booking_confirmation_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/saved_shops_screen.dart';
import 'screens/change_password_screen.dart';

const _publicPaths = {'/splash', '/onboarding', '/login', '/register'};

final router = GoRouter(
  initialLocation: '/splash',
  refreshListenable: auth,
  redirect: (context, state) {
    final loc = state.matchedLocation;
    final loggedIn = auth.loggedIn;
    final isPublic = _publicPaths.contains(loc);
    if (!loggedIn && !isPublic) return '/login';
    if (loggedIn && loc == '/login') return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          ScaffoldWithNavigation(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/repair',
              builder: (_, state) => ServicesScreen(
                focusId: state.uri.queryParameters['focus'],
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/parts', builder: (_, _) => const PartsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
    GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
    GoRoute(
      path: '/shop/:id',
      builder: (_, state) =>
          ShopDetailScreen(shopId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/part/:id',
      builder: (_, state) =>
          PartDetailScreen(partId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/services',
      builder: (_, state) =>
          ServicesScreen(focusId: state.uri.queryParameters['focus']),
    ),
    GoRoute(
      path: '/book',
      builder: (_, state) => BookingScreen(
        extra: state.extra is Map<String, dynamic>
            ? state.extra as Map<String, dynamic>
            : null,
      ),
    ),
    GoRoute(
      path: '/booking/confirm',
      builder: (_, state) =>
          BookingConfirmationScreen(booking: state.extra as Booking),
    ),
    GoRoute(path: '/saved', builder: (_, _) => const SavedShopsScreen()),
    GoRoute(
      path: '/notifications',
      builder: (_, _) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (_, _) => const ChangePasswordScreen(),
    ),
  ],
);

class ScaffoldWithNavigation extends StatelessWidget {
  const ScaffoldWithNavigation({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: navigationShell.goBranch,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'НҮҮР',
        ),
        NavigationDestination(
          icon: Icon(Icons.build_outlined),
          selectedIcon: Icon(Icons.build),
          label: 'ЗАСВАР',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'СЭЛБЭГ',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'ЗАХИАЛГА',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'ПРОФАЙЛ',
        ),
      ],
    ),
  );
}
