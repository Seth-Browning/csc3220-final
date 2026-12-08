import 'package:flutter/cupertino.dart';

class NavigationEntry {
  String identifier;
  List<Widget>? appBarActions;
  Widget appBarTitle;
  Widget screenToDisplay;

  NavigationEntry({
    required this.identifier,
    required this.appBarTitle,
    required this.screenToDisplay,
    this.appBarActions,
  });
}

class BottomBarNavigationEntry extends NavigationEntry {
  int bottomBarIndex;
  String label;
  Widget? activeIcon;
  Widget icon;

  BottomBarNavigationEntry({
    required super.identifier,
    required super.appBarTitle,
    required super.screenToDisplay,
    required this.bottomBarIndex,
    required this.label,
    required this.icon,
    super.appBarActions,
    this.activeIcon,
  });
}

class NavigationAssistant {
  final List<NavigationEntry> _entries = [];
  final int _defaultBottomBarIndex;
  int _selectedBottomBarIndex;

  NavigationAssistant({required this._defaultBottomBarIndex}) : _selectedBottomBarIndex = _defaultBottomBarIndex;

  void register(NavigationEntry entry) {
    if (_entries.any((e) => e.identifier == entry.identifier)) {
      throw Exception('An entry with ${entry.identifier} already exists');
    }

    if (entry is BottomBarNavigationEntry &&
        _entries.whereType<BottomBarNavigationEntry>().any(
          (e) => e.bottomBarIndex == entry.bottomBarIndex,
        )) {
      throw Exception(
        'A bottom bar entry already has index ${entry.bottomBarIndex}',
      );
    }

    _entries.add(entry);
  }

  void changeBottomBarIndex(int newIndex) {
    if (!_entries.whereType<BottomBarNavigationEntry>().any((e) => e.bottomBarIndex == newIndex)) {
      _selectedBottomBarIndex = _defaultBottomBarIndex;
    }

    _selectedBottomBarIndex = newIndex;
  }

  BottomBarNavigationEntry get getCurrentlySelectedBottomBarEntry {
    return _entries.whereType<BottomBarNavigationEntry>().firstWhere((ent) => ent.bottomBarIndex == _selectedBottomBarIndex);
  }

  List<BottomBarNavigationEntry> get bottomBarEntries => _entries.whereType<BottomBarNavigationEntry>().toList();
}
