// -----------------------------------------------------------------------
// Filename: screen_alternative.dart
// Original Author: Dan Grissom
// Creation Date: 10/31/2024
// Copyright: (c) 2024 CSC322
// Description: This file contains the screen for a dummy alternative screen
//               history screen.

//////////////////////////////////////////////////////////////////////////
// Imports
//////////////////////////////////////////////////////////////////////////

// Flutter imports
import 'dart:async';

// Flutter external package imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc322_starter_app/api_helpers/meals_api.dart';
import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// App relative file imports
import '../../util/message_display/snackbar.dart';

//////////////////////////////////////////////////////////////////////////
// StateFUL widget which manages state. Simply initializes the state object.
//////////////////////////////////////////////////////////////////////////
class ScreenMeals extends ConsumerStatefulWidget {
  static const routeName = '/alternative';

  @override
  ConsumerState<ScreenMeals> createState() => _ScreenMealsState();
}

//////////////////////////////////////////////////////////////////////////
// The actual STATE which is managed by the above widget.
//////////////////////////////////////////////////////////////////////////
class _ScreenMealsState extends ConsumerState<ScreenMeals> {
  // The "instance variables" managed in this state
  bool _isInit = true;
  final mealDb = TheMealDB();

  final List<Meal> _meals = [];

  ////////////////////////////////////////////////////////////////
  // Runs the following code once upon initialization
  ////////////////////////////////////////////////////////////////
  @override
  void didChangeDependencies() {
    // If first time running this code, update provider settings
    if (_isInit) {
      _init();
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
  }

  ////////////////////////////////////////////////////////////////
  // Initializes state variables and resources
  ////////////////////////////////////////////////////////////////
  Future<void> _init() async {}

  //////////////////////////////////////////////////////////////////////////
  // Primary Flutter method overridden which describes the layout and bindings for this widget.
  //////////////////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    // Return the scaffold
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        shape: ShapeBorder.lerp(CircleBorder(), StadiumBorder(), 0.5),
        onPressed: () => Snackbar.show(
          SnackbarDisplayType.SB_INFO,
          'You clicked the floating button on the alternate screen!',
          context,
        ),
        splashColor: Theme.of(context).primaryColor,
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          verticalDirection: VerticalDirection.down,
          mainAxisAlignment: .start,
          crossAxisAlignment: .stretch,
          spacing: 4,
          children: [
            Text(
              'Choose what sounds good. We\'ll combine duplicates and sort the ingredients into your list.',
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Row(
                  mainAxisAlignment: .spaceEvenly,
                  children: [
                    Text('M', style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                      'Tu',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text('W', style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                      'Th',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text('F', style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                      'Sa',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      'Su',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text('This week\'s dinners.'),
                  TextButton(onPressed: () {}, child: Text('Browse All')),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: StreamBuilder<QuerySnapshot>(
                stream: meals,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Something went wrong');
                  }

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final items = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index].data() as Map<String, dynamic>;
                      return MealPreviewTile(
                        mealInfo: Meal(
                          id: item['id'],
                          meal: item['meal'],
                          category: item['category'],
                          area: item['area'],
                          country: item['country'],
                          instructions: item['instructions'],
                          thumbnailUrl: item['thumbnail'],
                          tags: item['tags'],
                          youtubeVideo: item['youtube'],
                          ingredientsAndMeasures:
                              (item['ingredients'] as Map<String, dynamic>).map(
                                (s, d) => MapEntry(s, d.toString()),
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            ElevatedButton(
              child: Text('Add # ingredients'),
              onPressed: () {
                Snackbar.show(
                  SnackbarDisplayType.SB_INFO,
                  'You have clicked to add meal ingredients',
                  context,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
