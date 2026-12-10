import 'dart:ffi';

import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class ScreenMealDetail extends ConsumerStatefulWidget {
  ScreenMealDetail({
    super.key,
    required this.selectedMeal,
    this.alreadyInList = MealStatus.NotInList,
  });

  Meal selectedMeal;
  MealStatus alreadyInList;

  @override
  ConsumerState<ScreenMealDetail> createState() => _ScreenMealDetailState();
}

class _ScreenMealDetailState extends ConsumerState<ScreenMealDetail> {
  Future<void> _openInBrowser(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  DateTime? selectedDate;

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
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
    final ingredients = widget.selectedMeal.ingredientsAndMeasures.keys
        .map(
          (k) => ListTile(
            title: Text(k),
            subtitle: Text(widget.selectedMeal.ingredientsAndMeasures[k] ?? ''),
          ),
        )
        .toList();

    final instructions = widget.selectedMeal.instructions
        .split('\\r\\n')
        .map(
          (instruction) =>
              Text(instruction, style: Theme.of(context).textTheme.bodyLarge),
        )
        .toList();

    final List<Widget> optional = [];

    if (widget.alreadyInList == MealStatus.InListWithDate) {
      optional.add(SizedBox(height: 8));
      optional.add(
        ElevatedButton(
          child: Text('Add Ingredients to Grocery List'),
          onPressed: () async {
            addMultipleGroceryItems(
              parseIngredients(widget.selectedMeal.ingredientsAndMeasures),
            );
          },
        ),
      );
    } else if (widget.alreadyInList == MealStatus.InListNoDate) {
      optional.add(SizedBox(height: 8));
      optional.add(TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Select a Date',
                  hintText: 'Choose a date',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(
                  text: selectedDate == null ? '' : '${selectedDate!.month}/${selectedDate!.day}/${selectedDate!.year}',
                ),
                onTap: pickDate,
              ),);
      optional.add(      
        ElevatedButton(
          child: Text('Add Meal to calendar'),
          onPressed: () async {
            if (selectedDate != null) {
              await addMealPlan(
                widget.selectedMeal.mealDocumentId!,
                selectedDate!,
                MealTimes.Dinner,
              );
              ref.read(providerPrimaryBottomNavTabIndex.notifier).popScreen();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Error: Please select a date'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: .circular(10)),
                duration: Duration(seconds: 3)
              ));
            }

          },
        ),
      );
    }

    Widget? floatingButton = null;

    if (widget.alreadyInList == MealStatus.NotInList) {
      floatingButton = IconButton(
        icon: Icon(Icons.add),
        onPressed: () {
          addMeal(widget.selectedMeal);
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
                widget.selectedMeal.meal,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontWeight: .bold,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              if (widget.selectedMeal.tags != null)
                Text(
                  widget.selectedMeal.tags,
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
              if (widget.selectedMeal.youtubeVideo != '')
                Card(
                  child: ExpansionTile(
                    title: Text('Video Demonstration'),
                    children: [
                      TextButton(
                        child: Text('Youtube'),
                        onPressed: () async {
                          try {
                            _openInBrowser(widget.selectedMeal.youtubeVideo);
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
