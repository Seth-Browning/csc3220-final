
class Meal {
  String? mealDocumentId;
  String mealDatabaseId;
  String meal;
  String category;
  String area;
  String country;
  String instructions;
  String thumbnailUrl;
  String tags;
  String youtubeVideo;
  Map<String, String> ingredientsAndMeasures;

  Meal({
    required this.mealDatabaseId,
    required this.meal,
    required this.category,
    required this.area,
    required this.country,
    required this.instructions,
    required this.thumbnailUrl,
    required this.tags,
    required this.youtubeVideo,
    required this.ingredientsAndMeasures,
    this.mealDocumentId
  });

  factory Meal.fromJson(Map<String, dynamic> json
    //, Map<String, String> ingredientsAndMeasures
  ) {
    final ingredients = (json['ingredients'] as Map<String, dynamic>).map((s, d) => MapEntry(s, d.toString()));

    return Meal(
      mealDocumentId: json['id'],
      mealDatabaseId: json['mealDatabaseId'],
      meal: json['meal'],
      category: json['category'] ?? '',
      area: json['area'] ?? '',
      country: json['country'] ?? '',
      instructions: json['instructions'],
      thumbnailUrl: json['thumbnail'] ?? '',
      tags: json['tags'] ?? '',
      youtubeVideo: json['youtube'] ?? '',
      ingredientsAndMeasures: ingredients,
    );
  }
}