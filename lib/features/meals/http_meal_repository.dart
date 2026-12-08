import 'dart:convert';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/file_cache.dart';
import 'meal.dart';
import 'meal_repository.dart';

class HttpMealRepository implements MealRepository {
  HttpMealRepository(this._api, this._cache);

  final ApiClient _api;
  final FileCache _cache;

  @override
  Future<MealListResult> searchMeals(String query) async {
    try {
      final data = await _api.get(
        '/api/json/v1/1/search.php',
        queryParameters: {'s': query.trim()},
      );
      if (data is! Map<String, dynamic>) {
        throw const BadResponseException('Meal search: expected JSON object');
      }
      final rawMeals = data['meals'];
      if (rawMeals == null) {
        return const MealListResult(items: []);
      }
      if (rawMeals is! List) {
        throw const BadResponseException('Meal.meals: expected List');
      }

      final meals = rawMeals.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const BadResponseException('Meal item: expected Map');
        }
        return Meal.fromJson(item);
      }).toList();

      if (query.trim().isEmpty && meals.isNotEmpty) {
        await _cache.write(jsonEncode(rawMeals));
      }
      return MealListResult(items: meals);
    } on NoConnectionException {
      if (query.trim().isEmpty) {
        final cached = await _cache.read();
        if (cached != null) {
          final decoded = jsonDecode(cached.rawJson);
          if (decoded is List) {
            final meals = decoded
                .whereType<Map<String, dynamic>>()
                .map(Meal.fromJson)
                .toList();
            return MealListResult(
              items: meals,
              isFromCache: true,
              cachedAt: cached.savedAt,
            );
          }
        }
      }
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('Meal parse error: $e');
    }
  }
}
