import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../meals/meals_screen.dart';
import '../trips/trips_notifier.dart';
import '../trips/trips_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Используем select, чтобы бейдж перестраивался только при изменении количества поездок,
    // а не при переключении флага isLoading или ошибки в TripsNotifier (требование R18).
    final tripsCount = context.select<TripsNotifier, int>(
      (n) => n.items.length,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip & Meal Planner'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(label: Text('Trips: $tripsCount')),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [MealsScreen(), TripsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Icon(Icons.flight_takeoff),
            label: 'My Trips',
          ),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
