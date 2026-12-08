import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class MealsCalendar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      focusedDay: DateTime.now(),
      firstDay: DateTime.now().add(Duration(days: -365 * 10)),
      lastDay: DateTime.now().add(Duration(days: 365 * 10)),
      onFormatChanged: (format) {},
    );
  }
}
