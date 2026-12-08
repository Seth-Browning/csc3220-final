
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

  static Future<dynamic> getMealsByName(String mealName) async {
    final url = Uri.parse('${baseUrl}search.php?s=${mealName}');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) return [];
    if (parsedResponse['meals'] == null) return [];

    final mealJson = parsedResponse['meals'] as List<dynamic>;
    return mealJson.map((m) => Meal.fromMealDBJson(m, _ingredientMeasures(m))).toList();
  }

  static Future<dynamic> mealDetails(String mealIdString) async {
    final url = Uri.parse('${baseUrl}lookup.php?i=$mealIdString');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) throw Exception('Null response');

    if (parsedResponse['meals'] == null) throw Exception('Id doesn\'t exist');

    final mealJson = parsedResponse['meals'][0];
    //final ingredientMeasures = _ingredientMeasures(mealJson);
    return Meal.fromMealDBJson(mealJson, _ingredientMeasures(mealJson));
  }

  static Future<Meal> randomMeal() async {
    final url = Uri.parse('${baseUrl}random.php');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) {
      throw Exception('Null response');
    }

    final mealJson = parsedResponse['meals'][0];
    print('mealJson');
    print(mealJson);
    
    //final ingredientMeasures = _ingredientMeasures(mealJson);
    return Meal.fromMealDBJson(mealJson, _ingredientMeasures(mealJson));
  }

  static Future<dynamic> filterByFirstLetter(String firstLetter) async {
    final url = Uri.parse('${baseUrl}search.php?f=${firstLetter}');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) return [];
    if (parsedResponse['meals'] == null || parsedResponse['meals'] == 'no data found') return [];

    final mealJson = parsedResponse['meals'] as List<dynamic>;
    return mealJson.map((m) => Meal.fromMealDBJson(m, _ingredientMeasures(m))).toList();
  }

  /// Gets the ids of meals that have the main ingredient
  ///
  ///
  static Future<dynamic> filterByMainIngredient(String mainIngredient) async {
    final url = Uri.parse('${baseUrl}filter.php?i=${mainIngredient}');
    final response = await http.get(url);

    final parsedResponse = _handleResponse(response);
    if (parsedResponse == null) return [];
    if (parsedResponse['meals'] == null) return [];

    final mealJson = parsedResponse['meals'] as List<dynamic>;
    return mealJson.map((m) => m['idMeal']).toList();
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    throw Exception('API Error: ${response.statusCode} - ${response.body}');
  }

  static Map<String, String> _ingredientMeasures(dynamic mealJson) {
    final Map<String, String> ingredientMeasures = Map<String, String>();
    for (int i = 1; i <= 20; i++) {
      final ingredient = mealJson['strIngredient$i'];
      final measure = mealJson['strMeasure$i'];
      if (ingredient == null || ingredient == '') continue;

      ingredientMeasures[ingredient] = measure;
    }
    return ingredientMeasures;
  }

}