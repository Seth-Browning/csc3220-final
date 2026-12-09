import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ScreenMealDetail extends StatelessWidget {
  ScreenMealDetail({
    super.key,
    required this.selectedMeal,
    this.alreadyInList = false,
  });

  Meal selectedMeal;
  bool alreadyInList;

  Future<void> _openInBrowser(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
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


    return Scaffold(
      floatingActionButton: alreadyInList
          ? null
          : IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                addMeal(selectedMeal);
              },
              splashColor: Theme.of(context).colorScheme.secondary,
            ),
      floatingActionButtonLocation: alreadyInList ? null : .miniEndTop,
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
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
