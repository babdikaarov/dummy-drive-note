import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/add_engine_hours_screen.dart';
import 'screens/add_service_screen.dart';
import 'screens/car_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen()),
      GoRoute(
        path: '/cars/:id',
        builder: (context, state) =>
            CarDetailScreen(carId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cars/:id/service',
        builder: (context, state) =>
            AddServiceScreen(carId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cars/:id/engine-hours',
        builder: (context, state) =>
            AddEngineHoursScreen(carId: state.pathParameters['id']!),
      ),
    ],
  );
}
