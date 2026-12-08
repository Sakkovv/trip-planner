import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/meals/fake_meal_repository.dart';
import 'package:trip_planner/features/meals/meals_notifier.dart';
import 'package:trip_planner/features/trips/fake_trip_repository.dart';
import 'package:trip_planner/features/trips/trip.dart';
import 'package:trip_planner/features/trips/trips_notifier.dart';

void main() {
  test(
    'MealsNotifier loads items and exposes NoConnectionException on failure',
    () async {
      final repo = FakeMealRepository();
      final notifier = MealsNotifier(repo);

      await notifier.load('Italian');
      expect(notifier.items.length, 1);
      expect(notifier.error, isNull);

      repo.shouldFail = true;
      await notifier.load('');
      expect(notifier.items, isEmpty);
      expect(notifier.error, isA<NoConnectionException>());
    },
  );

  test(
    'TripsNotifier creates and deletes trips via FakeTripRepository',
    () async {
      final repo = FakeTripRepository();
      final notifier = TripsNotifier(repo);

      await notifier.load();
      expect(notifier.items.length, 2);

      final created = await notifier.saveTrip(
        Trip(
          id: '',
          countryName: 'Kazakhstan',
          countryCode: 'KZ',
          startDate: DateTime(2027, 5, 1),
          endDate: DateTime(2027, 5, 4),
          budget: 900,
          notes: 'Almaty',
          rating: 5,
          status: 'planned',
        ),
      );
      expect(notifier.items.length, 3);

      await notifier.deleteTrip(created.id);
      expect(notifier.items.length, 2);
    },
  );
}
