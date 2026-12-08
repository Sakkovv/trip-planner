import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../trips/trip.dart';
import '../trips/trip_form_screen.dart';
import 'meal.dart';

class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({super.key, required this.meal});
  static const routeName = '/meal-detail';

  final Meal meal;

  Future<void> _openUrl(BuildContext context, Uri uri) async {
    final mode = uri.scheme == 'http' || uri.scheme == 'https'
        ? LaunchMode.inAppBrowserView
        : LaunchMode.externalApplication;
    final launched = await launchUrl(uri, mode: mode);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Не удалось открыть: $uri')));
    }
  }

  Future<void> _addToTrips(BuildContext context) async {
    final now = DateTime.now();
    final draft = Trip(
      id: '',
      countryName: '${meal.area} (${meal.name})',
      countryCode: meal.area
          .substring(0, meal.area.length >= 2 ? 2 : 1)
          .toUpperCase(),
      startDate: now.add(const Duration(days: 7)),
      endDate: now.add(const Duration(days: 12)),
      budget: 1000,
      notes: 'Try ${meal.name} (${meal.category})',
      rating: 5,
      status: 'planned',
    );
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute(builder: (_) => TripFormScreen(initialTrip: draft)),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Поездка "${saved.countryName}" добавлена')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ytUrl = meal.media.youtubeUrl;
    return Scaffold(
      appBar: AppBar(title: Text(meal.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${meal.area} · ${meal.category} · ~${meal.estimatedMinutes} мин',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(meal.instructions),
          const SizedBox(height: 20),
          if (ytUrl != null)
            OutlinedButton.icon(
              onPressed: () => _openUrl(context, Uri.parse(ytUrl)),
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Смотреть видеорецепт (https)'),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _openUrl(
              context,
              Uri(scheme: 'mailto', path: 'culinary@tripplanner.kz'),
            ),
            icon: const Icon(Icons.email_outlined),
            label: const Text('Спросить гида по кухне (mailto)'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _addToTrips(context),
            icon: const Icon(Icons.add_location_alt),
            label: const Text('Add to my trips'),
          ),
        ],
      ),
    );
  }
}
