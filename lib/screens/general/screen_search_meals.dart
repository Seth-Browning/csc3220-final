import 'package:csc322_starter_app/api_helpers/meals_api.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/widgets/grocery/meal_preview_tile.dart';
import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScreenSearchMeals extends ConsumerStatefulWidget {
  ScreenSearchMeals({super.key});

  @override
  ConsumerState<ScreenSearchMeals> createState() => _ScreenSearchMealsState();
}

class _ScreenSearchMealsState extends ConsumerState<ScreenSearchMeals> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();

  List<Meal> searchResults = [];
  bool isSearching = false;

  @override
  void dispose() {
    _textController.dispose();
    // TODO: implement dispose
    super.dispose();
  }

  void getResultsFromSearch() async {
    final searchTerm = _textController.text;

    setState(() {
      searchResults = [];
      isSearching = true;
    });

    final matchingNames = await TheMealDB.getMealsByName(searchTerm);
    final matchingIngredients = await TheMealDB.filterByMainIngredient(
      searchTerm,
    );
    final matchingFirstLetter = await TheMealDB.filterByFirstLetter(searchTerm);

    setState(() {
      searchResults = [...matchingNames, ...matchingFirstLetter];
      print(searchResults);
      isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    Widget mealList = Center(child: Text('Found no Results'));

    if (isSearching) {
      mealList = Center(child: CircularProgressIndicator());
    } else if (searchResults.length > 0) {
      mealList = ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return MealPreviewTile(mealInfo: searchResults[index]);
                },
                itemCount: searchResults.length,
              );
    }


    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(providerPrimaryBottomNavTabIndex.notifier).popScreen();
        },
        child: Icon(Icons.arrow_back_rounded),
        shape: ShapeBorder.lerp(CircleBorder(), CircleBorder(), 1),
        mini: true,
      ),
      floatingActionButtonLocation: .startTop,
      body: Form(
        key: _formKey,

        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 50),
              TextFormField(
                controller: _textController,
                decoration: InputDecoration(
                  labelText: 'Search',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a search term';
                  }
                  return null;
                },
              ),
              ElevatedButton(
                child: Text('Go'),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    getResultsFromSearch();
                  }
                },
              ),
              mealList,
            ],
          ),
        ),
      ),

      // ListView.builder(
      //   itemCount: searchResults.length,
      //   itemBuilder: (context, index) {},
      // ),
    );
  }
}
