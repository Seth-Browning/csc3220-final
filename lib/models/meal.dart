
class Meal {
  String id;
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
    required this.id,
    required this.meal,
    required this.category,
    required this.area,
    required this.country,
    required this.instructions,
    required this.thumbnailUrl,
    required this.tags,
    required this.youtubeVideo,
    required this.ingredientsAndMeasures,
  });

  factory Meal.fromJson(Map<String, dynamic> json, Map<String, String> ingredientsAndMeasures) {
    return Meal(
      id: json['idMeal'],
      meal: json['strMeal'],
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      country: json['strCountry'] ?? '',
      instructions: json['strInstructions'],
      thumbnailUrl: json['strMealThumb'] ?? '',
      tags: json['strTags'] ?? '',
      youtubeVideo: json['strYoutube'] ?? '',
      ingredientsAndMeasures: ingredientsAndMeasures
    );
  }
}