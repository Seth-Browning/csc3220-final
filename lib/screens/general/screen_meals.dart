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
import 'package:csc322_starter_app/screens/general/screen_search_meals.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:csc322_starter_app/widgets/grocery/meals_calendar.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:date_picker_timeline/date_picker_timeline.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  DateTime lowestDateSelected = DateTime.now().add(Duration(days: -1));
  DateTime highestDateSelected = DateTime.now().add(Duration(days: 7));

  final _dateController = DatePickerController();
  DateTime _selectedDate = DateTime.now();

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
    int currentDate = DateTime.now().weekday;
    final styleNotSelected = Theme.of(context).textTheme.headlineSmall;
    final styleSelected = Theme.of(context).textTheme.headlineSmall!
        .copyWith(color: Colors.green);

    // Return the scaffold
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        shape: ShapeBorder.lerp(CircleBorder(), StadiumBorder(), 0.5),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (sheetContext) => MealsCalendar(),
          );
        },
        splashColor: Theme.of(context).primaryColor,
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: .max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            const Text(
              "Choose what sounds good. We'll combine duplicates and sort "
              "the ingredients into your list.",
            ),

            const SizedBox(height: 16),

            Expanded(
              flex: 1,
              child: Card(
                margin: const EdgeInsets.all(4),
                child: DatePicker(
                  lowestDateSelected,
                  controller: _dateController,
                  width: 50,
                  initialSelectedDate: _selectedDate,
                  daysCount: 7,
                  selectionColor: Theme.of(context).colorScheme.secondary,
                  onDateChange: (newDateTime) {
                    setState(() {
                      _selectedDate = newDateTime;
                    });
                  },
                ),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Today's meals."),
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
              flex: 3,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: mealPlanStreamInRange(
                  lowestDateSelected,
                  highestDateSelected,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final mealPlan = snapshot.data ?? [];

                  if (mealPlan.isEmpty) {
                    return Center(child: Text('No meals plannted'));
                  }

                  final mealIds = mealPlan
                      .where((plan) {
                        final plannedDate = (plan['scheduledDate'] as Timestamp).toDate();
                        return plannedDate.day == _selectedDate.day &&
                            plannedDate.month == _selectedDate.month &&
                            plannedDate.year == _selectedDate.year;
                      })
                      .map((plan) => plan['mealId'] as String)
                      .toList();

                  return FutureBuilder<List<Meal>>(
                    future: getMealsFromListOfIds(mealIds),
                    builder: (context, mealSnapshots) {
                      if (mealSnapshots.connectionState ==
                          ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (mealSnapshots.hasError) {
                        return Center(child: Text('Could not load meals'));
                      }

                      final meals = mealSnapshots.data ?? [];

                      if (meals.isEmpty)
                        return Center(child: Text('No meals found'));

                      return ListView.builder(
                        itemCount: meals.length,
                        itemBuilder: (context, index) {
                          return MealPreviewTile(
                            mealInfo: meals[index],
                            alreadyInList: MealStatus.InListWithDate,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text("All meals.")],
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

            ElevatedButton(
              onPressed: () {
                Snackbar.show(
                  SnackbarDisplayType.SB_INFO,
                  'You have clicked to add meal ingredients',
                  context,
                );
              },
              child: const Text('Add # ingredients'),
            ),
          ],
        ),
      ),
    );
  }
}
