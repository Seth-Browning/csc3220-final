import 'package:csc322_starter_app/models/meal.dart';
import 'package:csc322_starter_app/screens/general/screen_meal_detail.dart';
import 'package:flutter/material.dart';

enum MealStatus {
  NotInList,
  InListNoDate,
  InListWithDate
}

class MealPreviewTile extends StatelessWidget {
  final Meal mealInfo;
  final MealStatus alreadyInList;

  MealPreviewTile({
    super.key,
    required this.mealInfo,
    this.alreadyInList = MealStatus.NotInList,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (sheetContext) {
            return ScreenMealDetail(selectedMeal: mealInfo, alreadyInList: alreadyInList,);
          },
        );
      },
      child: Card(
        child: Row(
          mainAxisAlignment: .spaceAround,
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  children: [
                    Text(
                      mealInfo.meal,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (mealInfo.category != '')
                      Text(
                        mealInfo.category,
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(color: Colors.grey),
                      ),
                    if (mealInfo.area != '')
                      Text(
                        mealInfo.area,
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Image.network(mealInfo.thumbnailUrl, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }
}
