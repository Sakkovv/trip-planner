import '../../core/api/api_exception.dart';
import 'meal_media.dart';

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.media,
  });

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final MealMedia media;

  // Вычисляемое свойство в модели (R16)
  int get estimatedMinutes => (instructions.length / 25).round().clamp(15, 120);

  factory Meal.fromJson(Map<String, dynamic> json) {
    final id = json['idMeal'];
    if (id is! String) {
      throw const BadResponseException('Meal.idMeal: expected String');
    }
    final name = json['strMeal'];
    if (name is! String) {
      throw const BadResponseException('Meal.strMeal: expected String');
    }
    final category = json['strCategory'];
    if (category != null && category is! String) {
      throw const BadResponseException('Meal.strCategory: expected String?');
    }
    final area = json['strArea'];
    if (area != null && area is! String) {
      throw const BadResponseException('Meal.strArea: expected String?');
    }
    final instructions = json['strInstructions'];
    if (instructions != null && instructions is! String) {
      throw const BadResponseException('Meal.strInstructions: expected String?');
    }

    return Meal(
      id: id,
      name: name,
      category: (category is String && category.isNotEmpty) ? category : 'General',
      area: (area is String && area.isNotEmpty) ? area : 'International',
      instructions: instructions is String ? instructions : '',
      media: MealMedia.fromJson(json),
    );
  }

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strCategory': category,
        'strArea': area,
        'strInstructions': instructions,
        ...media.toJson(),
      };

  Meal copyWith({
    String? id,
    String? name,
    String? category,
    String? area,
    String? instructions,
    MealMedia? media,
  }) =>
      Meal(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        area: area ?? this.area,
        instructions: instructions ?? this.instructions,
        media: media ?? this.media,
      );
}