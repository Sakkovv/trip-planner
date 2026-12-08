import '../../core/api/api_exception.dart';

class MealMedia {
  const MealMedia({
    required this.thumbnailUrl,
    this.youtubeUrl,
  });

  final String thumbnailUrl;
  final String? youtubeUrl;

  factory MealMedia.fromJson(Map<String, dynamic> json) {
    final thumb = json['strMealThumb'];
    if (thumb is! String) {
      throw const BadResponseException('Meal.media.strMealThumb: expected String');
    }
    final yt = json['strYoutube'];
    if (yt != null && yt is! String) {
      throw const BadResponseException('Meal.media.strYoutube: expected String?');
    }
    return MealMedia(
      thumbnailUrl: thumb,
      youtubeUrl: (yt is String && yt.trim().isNotEmpty) ? yt : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'strMealThumb': thumbnailUrl,
        'strYoutube': youtubeUrl,
      };

  MealMedia copyWith({
    String? thumbnailUrl,
    String? youtubeUrl,
  }) =>
      MealMedia(
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      );
}