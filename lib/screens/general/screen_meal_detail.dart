import 'dart:ffi';

import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ScreenMealDetail extends StatelessWidget {
  ScreenMealDetail({
    super.key,
    required this.selectedMeal,
    this.alreadyInList = MealStatus.NotInList,
  });

  Meal selectedMeal;
  MealStatus alreadyInList;

  Future<void> _openInBrowser(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  double parseQuantity(String input) {
    const fractions = {
      '½': 0.5,
      '⅓': 1 / 3,
      '⅔': 2 / 3,
      '¼': 0.25,
      '¾': 0.75,
      '⅕': 0.2,
      '⅖': 0.4,
      '⅗': 0.6,
      '⅘': 0.8,
      '⅙': 1 / 6,
      '⅚': 5 / 6,
      '⅛': 0.125,
      '⅜': 0.375,
      '⅝': 0.625,
      '⅞': 0.875,
    };

    input = input.trim();

    // Handle Unicode fractions
    for (final entry in fractions.entries) {
      if (input.contains(entry.key)) {
        final whole = input.replaceAll(entry.key, '').trim();
        return (double.tryParse(whole) ?? 0) + entry.value;
      }
    }

    // Handle mixed fractions (e.g. "1 1/2")
    final mixed = RegExp(r'^(\d+)\s+(\d+)/(\d+)$').firstMatch(input);

    if (mixed != null) {
      final whole = double.parse(mixed.group(1)!);
      final numerator = double.parse(mixed.group(2)!);
      final denominator = double.parse(mixed.group(3)!);

      return whole + numerator / denominator;
    }

    // Handle regular fractions (e.g. "1/2")
    final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(input);

    if (fraction != null) {
      return double.parse(fraction.group(1)!) /
          double.parse(fraction.group(2)!);
    }

    // Handle regular numbers and decimals
    return double.parse(input);
  }

  List<Map<String, dynamic>> parseIngredients(Map<String, String> ingredients) {
    List<Map<String, dynamic>> result = [];

    ingredients.forEach((name, amount) {
      final match = RegExp(r'^([\d./½⅓⅔¼¾⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞\s]+)\s*(.*)$')
          .firstMatch(amount);

      if (match != null) {
        result.add({
          'name': name,
          'quantity': parseQuantity(match.group(1)!),
          'unit': match.group(2)!.trim(),
        });
      }
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = selectedMeal.ingredientsAndMeasures.keys
        .map(
          (k) => ListTile(
            title: Text(k),
            subtitle: Text(selectedMeal.ingredientsAndMeasures[k] ?? ''),
          ),
        )
        .toList();

    final instructions = selectedMeal.instructions
        .split('\\r\\n')
        .map(
          (instruction) =>
              Text(instruction, style: Theme.of(context).textTheme.bodyLarge),
        )
        .toList();

    final List<Widget> optional = [];

    if (alreadyInList == MealStatus.InListWithDate) {
      optional.add(SizedBox(height: 8));
      optional.add(
        ElevatedButton(
          child: Text('Add Ingredients to Grocery List'),
          onPressed: () async {
            addMultipleGroceryItems(
              parseIngredients(selectedMeal.ingredientsAndMeasures),
            );
          },
        ),
      );
    } else if (alreadyInList == MealStatus.InListNoDate) {
      optional.add(SizedBox(height: 8));
      optional.add(
        ElevatedButton(
          child: Text('Add Meal to calendar'),
          onPressed: () async {

            await addMealPlan(selectedMeal.mealDocumentId!, DateTime.now(), MealTimes.Dinner);
          }
        ),
      );
    }

    Widget? floatingButton = null;

    if (alreadyInList == MealStatus.NotInList) {
      floatingButton = IconButton(
        icon: Icon(Icons.add),
        onPressed: () {
          addMeal(selectedMeal);
        },
        splashColor: Theme.of(context).colorScheme.secondary,
      );
    }

    return Scaffold(
      floatingActionButton: floatingButton,
      floatingActionButtonLocation: .miniEndTop,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            spacing: 4,
            mainAxisAlignment: .spaceEvenly,
            children: [
              SizedBox(height: 8),
              Text(
                selectedMeal.meal,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontWeight: .bold,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              if (selectedMeal.tags != null)
                Text(
                  selectedMeal.tags,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              Card(
                child: ExpansionTile(
                  title: Text('Ingredients'),
                  children: ingredients,
                ),
              ),
              SizedBox(height: 8),
              Card(
                child: ExpansionTile(
                  title: Text('Instructions'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: .spaceBetween,
                        spacing: 12,
                        children: instructions,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              if (selectedMeal.youtubeVideo != '')
                Card(
                  child: ExpansionTile(
                    title: Text('Video Demonstration'),
                    children: [
                      TextButton(
                        child: Text('Youtube'),
                        onPressed: () async {
                          try {
                            _openInBrowser(selectedMeal.youtubeVideo);
                          } catch (e) {}
                        },
                      ),
                    ],
                  ),
                ),
              ...optional,
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
