import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/meals/meal.dart';
import 'package:trip_planner/features/trips/trip.dart';

void main() {
  test(
    'Meal.fromJson parses nested MealMedia and computes estimatedMinutes',
    () {
      final meal = Meal.fromJson({
        'idMeal': '52771',
        'strMeal': 'Arrabiata',
        'strCategory': 'Pasta',
        'strArea': 'Italian',
        'strInstructions': 'A' * 500,
        'strMealThumb': 'https://img.test/1.jpg',
        'strYoutube': '',
      });

      expect(meal.id, '52771');
      expect(meal.media.thumbnailUrl, 'https://img.test/1.jpg');
      expect(meal.media.youtubeUrl, isNull);
      expect(meal.estimatedMinutes, 20);
    },
  );

  test(
    'Meal.fromJson throws BadResponseException on missing required field',
    () {
      expect(
        () => Meal.fromJson({'strMeal': 'No ID', 'strMealThumb': 'url'}),
        throwsA(isA<BadResponseException>()),
      );
    },
  );

  test(
    'Trip.fromJson parses ISO dates, numeric budget and computes durationDays',
    () {
      final trip = Trip.fromJson({
        'id': '10',
        'countryName': 'Japan',
        'countryCode': 'JP',
        'startDate': '2026-12-10T00:00:00.000Z',
        'endDate': '2026-12-14T00:00:00.000Z',
        'budget': 2500,
        'notes': 'Tokyo',
        'rating': 5.0,
        'status': 'planned',
      });

      expect(trip.budget, 2500.0);
      expect(trip.rating, 5);
      expect(trip.durationDays, 5);
    },
  );
}
