import 'package:csc322_starter_app/widgets/navigation/widget_primary_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScreenSearchMeals extends ConsumerStatefulWidget {
  ScreenSearchMeals({super.key});

  @override
  ConsumerState<ScreenSearchMeals> createState() => _ScreenSearchMealsState();
}

class _ScreenSearchMealsState extends ConsumerState<ScreenSearchMeals> {
  @override
  Widget build(BuildContext context) {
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
      body: Text('Search meals'),
    );
  }
}
