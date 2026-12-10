// -----------------------------------------------------------------------
// Filename: widget_primary_scaffold.dart
// Original Author: Dan Grissom
// Creation Date: 5/27/2024
// Copyright: (c) 2024 CSC322
// Description: This file contains the primary scaffold for the app.

//////////////////////////////////////////////////////////////////////////
// Imports
//////////////////////////////////////////////////////////////////////////
// Dart imports

// Flutter external package imports
import 'package:csc322_starter_app/screens/general/screen_all_meals.dart';
import 'package:csc322_starter_app/structures/stack.dart';
import 'package:csc322_starter_app/widgets/navigation/navigation_entry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// App relative file imports
import '../../screens/general/screen_meals.dart';
import '../../screens/general/screen_home.dart';
import 'widget_primary_app_bar.dart';
import 'widget_app_drawer.dart';
// import '../../main.dart';

//////////////////////////////////////////////////////////////////////////
// Localized provider for the current tab index
//////////////////////////////////////////////////////////////////////////
class PrimaryBottomNavTabIndex extends Notifier<List<Widget>> {
  @override
  List<Widget> build() {
    return [ScreenHome()];
  }

  void selectTab(Widget screen) => state = [screen];
  void pushScreen(Widget screen) {
    state = [...state, screen];
  }
  void popScreen() {
    if (state.length <= 1) return;

    state = state.sublist(0, state.length - 1);
  }
}

final providerPrimaryBottomNavTabIndex =
    NotifierProvider<PrimaryBottomNavTabIndex, List<Widget>>(
      PrimaryBottomNavTabIndex.new,
    );

//////////////////////////////////////////////////////////////////////////
// StateFUL widget which manages state. Simply initializes the
// state object.
//////////////////////////////////////////////////////////////////////////
class WidgetPrimaryScaffold extends ConsumerStatefulWidget {
  static const routeName = "/home";

  const WidgetPrimaryScaffold({super.key});

  @override
  // ignore: library_private_types_in_public_api
  ConsumerState<WidgetPrimaryScaffold> createState() =>
      _WidgetPrimaryScaffoldState();
}

final NavigationAssistant navAssist = NavigationAssistant(defaultBottomBarIndex: 0);

//////////////////////////////////////////////////////////////////////////
// The actual STATE which is managed by the above widget.
//////////////////////////////////////////////////////////////////////////
class _WidgetPrimaryScaffoldState extends ConsumerState<WidgetPrimaryScaffold> {
  // The "instance variables" managed in this state
  var _isInit = true;
  // int _currentTabIndex = 0;
  late Image shareImageFocus;
  late Image shareImageLightUnfocused;
  late Image shareImageDarkUnfocused;
  CupertinoTabController controller = CupertinoTabController();

  final DataStack<Widget> pageStack = DataStack<Widget>();
  // final NavigationAssistant navAssist = NavigationAssistant(
  //   defaultBottomBarIndex: 0,
  // );

  @override
  void initState() {
    super.initState();
    pageStack.push(ScreenHome());
    navAssist.register(
      BottomBarNavigationEntry(
        identifier: 'home',
        appBarTitle: Text('Home'),
        screenToDisplay: ScreenHome(),
        bottomBarIndex: 0,
        label: 'Home',
        activeIcon: Icon(Icons.home),
        icon: Icon(Icons.home),
      ),
    );
    navAssist.register(
      BottomBarNavigationEntry(
        identifier: 'scheduled',
        appBarTitle: Text('Schedules Meals'),
        screenToDisplay: ScreenScheduledMeals(),
        bottomBarIndex: 1,
        label: 'Scheduled',
        activeIcon: Icon(Icons.schedule),
        icon: Icon(Icons.schedule),
      ),
    );
    navAssist.register(
      BottomBarNavigationEntry(
        identifier: 'meals',
        appBarTitle: Text('Meals'),
        screenToDisplay: ScreenAllMeals(),
        bottomBarIndex: 2,
        label: 'Meals',
        activeIcon: Icon(Icons.rice_bowl),
        icon: Icon(Icons.rice_bowl),
      )
    );
  }

  ////////////////////////////////////////////////////////////////////////
  // Gets the current state of the providers for consumption on
  // this page
  ////////////////////////////////////////////////////////////////////////
  _init() async {
    // Get providers
  }

  ////////////////////////////////////////////////////////////////
  // Runs the following code once upon initialization
  ////////////////////////////////////////////////////////////////
  @override
  void didChangeDependencies() {
    // If first time running this code, update provider settings
    if (_isInit) {
      _init();
    }

    // Now initialized; run super method
    _isInit = false;
    super.didChangeDependencies();
  }

  ////////////////////////////////////////////////////////////////
  // Primary Flutter method overriden which describes the layout
  // and bindings for this widget.
  ////////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    // Get providers
    final appStack = ref.watch(providerPrimaryBottomNavTabIndex);
    final current = appStack.last;

    final currentBottomBar = navAssist.getCurrentlySelectedBottomBarEntry;

    // Return the scaffold
    return Scaffold(
      appBar: WidgetPrimaryAppBar(
        // Add a plus icon followed by the 3-dots vertical icon on the right
        actionButtons: currentBottomBar.appBarActions,
        title: currentBottomBar.appBarTitle,
      ),
      drawer: WidgetAppDrawer(),
      body: current,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentBottomBar.bottomBarIndex,
        onTap: (index) {
          navAssist.changeBottomBarIndex(index);
          ref
              .read(providerPrimaryBottomNavTabIndex.notifier)
              .selectTab(
                navAssist.getCurrentlySelectedBottomBarEntry.screenToDisplay,
              );
        },
        items: navAssist.bottomBarEntries
            .map(
              (ent) => BottomNavigationBarItem(
                label: ent.label,
                activeIcon: ent.activeIcon,
                icon: ent.icon,
              ),
            )
            .toList(),
        // items: [
        //   BottomNavigationBarItem(
        //     label: "Home",
        //     activeIcon: Icon(Icons.home),
        //     icon: Icon(Icons.home),
        //   ),
        //   BottomNavigationBarItem(
        //     label: "Meals",
        //     activeIcon: Icon(Icons.business),
        //     icon: Icon(Icons.business),
        //   ),
        //   BottomNavigationBarItem(
        //     label: "Repeats",
        //     activeIcon: Icon(Icons.repeat),
        //     icon: Icon(Icons.repeat),
        //   ),
        // ],
      ),
    );
  }
}
