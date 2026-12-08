import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/file_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_notifier.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/login_screen.dart';
import 'features/meals/fake_meal_repository.dart';
import 'features/meals/http_meal_repository.dart';
import 'features/meals/meal_repository.dart';
import 'features/meals/meals_notifier.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/home_screen.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsNotifier.load();
  final secureStore = Env.useFakes ? FakeSecureStore() : FlutterSecureStore();
  final initialToken = await secureStore.readToken();

  final httpClient = http.Client();
  final MealRepository mealRepo = Env.useFakes
      ? FakeMealRepository()
      : HttpMealRepository(
          ApiClient(httpClient, host: Env.host, secureStore: secureStore),
          FileCache(),
        );
  final TripRepository tripRepo = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(
          ApiClient(httpClient, host: Env.tripsHost, secureStore: secureStore),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(secureStore, initialToken: initialToken),
        ),
        ChangeNotifierProvider(create: (_) => MealsNotifier(mealRepo)),
        ChangeNotifierProvider(create: (_) => TripsNotifier(tripRepo)),
      ],
      child: const TripPlannerApp(),
    ),
  );
}

class TripPlannerApp extends StatelessWidget {
  const TripPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<SettingsNotifier, bool>((s) => s.isDarkMode);
    final isAuthed = context.read<AuthNotifier>().isAuthenticated;

    return MaterialApp(
      title: 'Trip Planner',
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      initialRoute: isAuthed ? HomeScreen.routeName : LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        AboutScreen.routeName: (_) => const AboutScreen(),
      },
    );
  }
}
