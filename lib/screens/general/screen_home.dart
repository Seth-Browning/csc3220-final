// -----------------------------------------------------------------------
// Filename: screen_home.dart
// Original Author: Dan Grissom
// Creation Date: 10/31/2024
// Copyright: (c) 2024 CSC322
// Description: This file contains the screen for a dummy home screen
//               history screen.

//////////////////////////////////////////////////////////////////////////
// Imports
//////////////////////////////////////////////////////////////////////////

// Flutter imports
import 'dart:async';
import 'dart:math';

// Flutter external package imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc322_starter_app/api_helpers/meals_api.dart';
import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:csc322_starter_app/screens/general/add_grocery_item_bottom.dart';
import 'package:csc322_starter_app/screens/general/screen_search_meals.dart';
import 'package:csc322_starter_app/widgets/grocery/grocery_item_tile.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_app_drawer.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// App relative file imports
import '../../util/message_display/snackbar.dart';

//////////////////////////////////////////////////////////////////////////
// StateFUL widget which manages state. Simply initializes the state object.
//////////////////////////////////////////////////////////////////////////
class ScreenHome extends ConsumerStatefulWidget {
  static const routeName = '/home';

  @override
  ConsumerState<ScreenHome> createState() => _ScreenHomeState();
}

//////////////////////////////////////////////////////////////////////////
// The actual STATE which is managed by the above widget.
//////////////////////////////////////////////////////////////////////////
class _ScreenHomeState extends ConsumerState<ScreenHome> {
  // The "instance variables" managed in this state
  bool _isInit = true;

  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();

  final mealDb = TheMealDB();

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

  String _getCurrentDayString() {
    final weekday = DateTime.now().weekday;

    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Invalid';
    }
  }

  String getTimeOfDay([DateTime? dateTime]) {
    final hour = (dateTime ?? DateTime.now()).hour;

    if (hour >= 5 && hour < 12) {
      return 'Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Evening';
    } else {
      return 'Night';
    }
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
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (sheetContext) {
              return AddGroceryItemBottom(sheetContext: sheetContext);
            },
          );
        },
        splashColor: Theme.of(context).primaryColor,
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          verticalDirection: VerticalDirection.down,
          mainAxisAlignment: .start,
          crossAxisAlignment: .stretch,
          spacing: 4,
          children: [
            IntrinsicHeight(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text('${_getCurrentDayString()} ${getTimeOfDay()}'),
                      StreamBuilder<List<Map<String, dynamic>>>(
                        stream: groceryStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Text('Unable to load');
                          }

                          if (!snapshot.hasData) {
                            return CircularProgressIndicator();
                          }

                          final data = snapshot.data!;
                          final countComplete = data
                              .where((e) => e['isPurchased'] == true)
                              .length;
                          return Text(
                            '$countComplete of ${data.length} complete',
                            style: Theme.of(context).textTheme.headlineMedium,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      child: ListTile(
                        title: Text('Meals'),
                        trailing: Icon(Icons.navigate_next),
                        onTap: () {
                          navAssist.changeBottomBarIndex(1);
                          ref
                              .read(providerPrimaryBottomNavTabIndex.notifier)
                              .selectTab(
                                navAssist
                                    .getCurrentlySelectedBottomBarEntry
                                    .screenToDisplay,
                              );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: groceryStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Something went wrong');
                  }

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final items = snapshot.data!;

                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      //print('Data: ${items[index].data()}');
                      final item = items[index];

                      return GroceryItemTile(
                        key: ValueKey(item['id']),
                        itemName: item['name'],
                        itemQuantity: item['quantity'],
                        quantityLabel: item['unit'],
                        dbDocId: item['id'],
                        isChecked: item['isPurchased'] ?? false,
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
