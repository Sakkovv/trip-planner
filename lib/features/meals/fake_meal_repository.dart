import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meal_media.dart';
import 'meal_repository.dart';

class FakeMealRepository implements MealRepository {
  FakeMealRepository({this.shouldFail = false});

  bool shouldFail;

  static const _seed = [
    Meal(
      id: '52771',
      name: 'Spicy Arrabiata Penne',
      category: 'Vegetarian',
      area: 'Italian',
      instructions:
          'Bring a large pot of water to a boil. Add kosher salt and pasta. Cook until al dente and toss with spicy tomato garlic sauce.',
      media: MealMedia(
        thumbnailUrl:
            'https://www.themealdb.com/images/media/meals/ustsqw1468250014.jpg',
        youtubeUrl: 'https://www.youtube.com/watch?v=1IszT_guI08',
      ),
    ),
    Meal(
      id: '52874',
      name: 'Beef and Mustard Pie',
      category: 'Beef',
      area: 'British',
      instructions:
          'Sear the beef until browned, simmer with onions, stock, and mustard for two hours, then bake under golden puff pastry.',
      media: MealMedia(
        thumbnailUrl:
            'https://www.themealdb.com/images/media/meals/sytuqu1511553755.jpg',
        youtubeUrl: 'https://www.youtube.com/watch?v=nMyBC9staMU',
      ),
    ),
    Meal(
      id: '52959',
      name: 'Baked Salmon with Fennel',
      category: 'Seafood',
      area: 'British',
      instructions:
          'Heat oven to 180C. Slice fennel and tomatoes, arrange salmon fillets on top, drizzle olive oil and bake for 20 minutes.',
      media: MealMedia(
        thumbnailUrl:
            'https://www.themealdb.com/images/media/meals/1548772327.jpg',
      ),
    ),
  ];

  @override
  Future<MealListResult> searchMeals(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (shouldFail) {
      throw const NoConnectionException();
    }
    final q = query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _seed
        : _seed
              .where(
                (m) =>
                    m.name.toLowerCase().contains(q) ||
                    m.area.toLowerCase().contains(q) ||
                    m.category.toLowerCase().contains(q),
              )
              .toList();
    return MealListResult(items: filtered);
  }
}
