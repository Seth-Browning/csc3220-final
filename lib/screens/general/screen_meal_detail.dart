
import 'package:csc322_starter_app/models/meal.dart';
import 'package:flutter/material.dart';

class ScreenMealDetail extends StatelessWidget {
  
  ScreenMealDetail({super.key, required this.selectedMeal});

  Meal selectedMeal;

  @override
  Widget build(BuildContext context) {

    final ingredients = selectedMeal.ingredientsAndMeasures.keys.map((k) => ListTile(title: Text(k), subtitle: Text(selectedMeal.ingredientsAndMeasures[k] ?? ''))).toList();

    return Scaffold(
      body: Column(
        children: [
          Text(selectedMeal.meal),
          if (selectedMeal.tags != null)
            Text(selectedMeal.tags),
          ExpansionTile(
            title: Text('Ingredients'),
            children: ingredients,
          ),
        ]
      ),
    );
  }
}