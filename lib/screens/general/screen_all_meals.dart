import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/screens/general/screen_search_meals.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScreenAllMeals extends ConsumerStatefulWidget {
  @override
  ConsumerState<ScreenAllMeals> createState() => _ScreenAllMeals();
}

class _ScreenAllMeals extends ConsumerState<ScreenAllMeals> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("All meals.", style: Theme.of(context).textTheme.headlineSmall),
                TextButton(
                  onPressed: () {
                    ref
                        .read(providerPrimaryBottomNavTabIndex.notifier)
                        .pushScreen(ScreenSearchMeals());
                  },
                  child: const Text('Browse All'),
                ),
              ],
            ),
        
            Expanded(
              flex: 2,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: mealsWithIds,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong'));
                  }
        
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
        
                  final items = snapshot.data ?? [];
        
                  if (items.isEmpty) {
                    return const Center(child: Text('No Meals'));
                  }
        
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final meal = Meal.fromFirebaseJson(items[index]);
        
                      return MealPreviewTile(
                        mealInfo: meal,
                        alreadyInList: MealStatus.InListNoDate,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
