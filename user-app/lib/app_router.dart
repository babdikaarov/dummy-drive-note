import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/add_car_screen.dart';
import 'screens/car_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/log_engine_hours_screen.dart';
import 'screens/log_service_screen.dart';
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
          path: '/cars/add', builder: (context, state) => const AddCarScreen()),
      GoRoute(
        path: '/cars/:id',
        builder: (context, state) =>
            CarDetailScreen(carId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cars/:id/log-service',
        builder: (context, state) =>
            LogServiceScreen(carId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cars/:id/log-engine-hours',
        builder: (context, state) =>
            LogEngineHoursScreen(carId: state.pathParameters['id']!),
      ),
    ],
  );
}
