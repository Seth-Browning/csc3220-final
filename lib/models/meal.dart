
class Meal {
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
}