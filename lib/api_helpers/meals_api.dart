
import 'dart:convert';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:http/http.dart' as http;

enum ImageSize {
  SMALL,
  MEDIUM,
  LARGE
}

class TheMealDB {
  static const String baseUrl = 'https://themealdb.com/api/json/v1/1/';

  Future<dynamic> getMealByName(String mealName) async {

  }

  Future<dynamic> mealDetails(String mealIdString) async {}

  Future<Meal> randomMeal() async {
    final url = Uri.parse('${baseUrl}random.php');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) {
      throw Exception('Null response');
    }

    final mealJson = parsedResponse['meals'][0];
    print('mealJson');
    print(mealJson);
    
    final Map<String, String> ingredientMeasures = Map<String, String>();
    for (int i = 1; i <= 20; i++) {
      final ingredient = mealJson['strIngredient$i'];
      final measure = mealJson['strMeasure$i'];
      if (ingredient == null) continue;

      ingredientMeasures[ingredient] = measure;
    }

    return Meal(
      meal: mealJson['strMeal'],
      category: mealJson['strCategory'] ?? '',
      area: mealJson['strArea'] ?? '',
      country: mealJson['strCountry'] ?? '',
      instructions: mealJson['strInstructions'],
      thumbnailUrl: mealJson['strMealThumb'] ?? '',
      tags: mealJson['strTags'] ?? '',
      youtubeVideo: mealJson['strYoutube'] ?? '',
      ingredientsAndMeasures: ingredientMeasures
    );


    throw Exception('Not implemented');
  }

  Future<dynamic> categories() async {}

  Future<dynamic> listCategories() async {}
  Future<dynamic> listAreas() async {}
  Future<dynamic> listIngredients() async {}

  Future<dynamic> filterByMainIngredient(String mainIngredient) async {}
  Future<dynamic> filterByCategory(String category) async {}
  Future<dynamic> filterByArea(String area) async {}

  Future<dynamic> mealThumbnail() async {}
  Future<dynamic> ingredientThumbnail() async {}

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    throw Exception('API Error: ${response.statusCode} - ${response.body}');
  }

}