import 'meal.dart';

class MealListResult {
  const MealListResult({
    required this.items,
    this.isFromCache = false,
    this.cachedAt,
  });

  final List<Meal> items;
  final bool isFromCache;
  final DateTime? cachedAt;
}

abstract interface class MealRepository {
  Future<MealListResult> searchMeals(String query);
}
