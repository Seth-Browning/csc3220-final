import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc322_starter_app/models/meal.dart';
import 'package:firebase_auth/firebase_auth.dart';

final _userId = FirebaseAuth.instance.currentUser!.uid;

Future<void> addGroceryItem(String name, int quantity, String unit) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('groceryItems')
      .add({
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'isPurchased': false,
        'createdAt': FieldValue.serverTimestamp(),
        'source': 'manual',
      });
}

Future<void> addMultipleGroceryItems(List<Map<String, dynamic>> items) async {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final WriteBatch batch = firestore.batch();
  final CollectionReference collection = firestore
      .collection('users')
      .doc(_userId)
      .collection('groceryItems');

  for (final item in items) {
    final DocumentReference docRef = collection.doc();
    batch.set(docRef, {
      'name': item['name'],
      'quantity': item['quantity'],
      'unit': item['unit'],
      'isPurchased': false,
      'createdAt': FieldValue.serverTimestamp(),
      'source': 'meal',
    });
  }

  await batch.commit();
}

Future<void> setGroceryItemPurchaseState(
  String documentId,
  bool isPurchased,
) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('groceryItems')
      .doc(documentId)
      .update({'isPurchased': isPurchased});
}

Future<void> deleteGroceryStoreItem(String documentId) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('groceryItems')
      .doc(documentId)
      .delete();
}

Stream<List<Map<String, dynamic>>> groceryStream = FirebaseFirestore.instance
    .collection('users')
    .doc(_userId)
    .collection('groceryItems')
    .snapshots()
    .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });

Stream<List<Map<String, dynamic>>> meals = FirebaseFirestore.instance
    .collection('users')
    .doc(_userId)
    .collection('meals')
    .snapshots()
    .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });

Stream<List<Map<String, dynamic>>> mealsWithIds = FirebaseFirestore.instance
    .collection('users')
    .doc(_userId)
    .collection('meals')
    .snapshots()
    .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });

Future<void> addMeal(Meal m) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('meals')
      .add({
        'area': m.area,
        'category': m.category,
        'country': m.country,
        'mealDatabaseId': m.mealDatabaseId,
        'ingredients': m.ingredientsAndMeasures,
        'instructions': m.instructions,
        'meal': m.meal,
        'tags': m.tags,
        'thumbnail': m.thumbnailUrl,
        'youtube': m.youtubeVideo,
      });
}

enum MealTimes { Breakfast, Lunch, Dinner }

Future<void> addMealPlan(
  String mealId,
  DateTime scheduledDate,
  MealTimes mealTime,
) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('mealPlans')
      .add({
        'mealId': mealId,
        'scheduledDate': scheduledDate,
        'mealTime': mealTime.toString(),
        'createdAt': FieldValue.serverTimestamp(),
      });
}

Stream<List<Map<String, dynamic>>> mealPlans = FirebaseFirestore.instance
    .collection('users')
    .doc(_userId)
    .collection('mealPlans')
    .snapshots()
    .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });

Stream<List<Map<String, dynamic>>> mealPlanStreamInRange(
  DateTime min,
  DateTime max,
) {
  return FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('mealPlans')
      .where(
        'scheduledDate',
        isGreaterThanOrEqualTo: min,
        isLessThanOrEqualTo: max,
      )
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList(),
      );
}

// Future<QuerySnapshot<Map<String, dynamic>>> getMealsFromListOfIds(
//   List<String> ids,
// ) async {
//   return await FirebaseFirestore.instance
//       .collection('users')
//       .doc(_userId)
//       .collection('meals')
//       .where(FieldPath.documentId, whereIn: ids)
//       .get();
// }

Future<List<Meal>> getMealsFromListOfIds(List<String> ids) async {
  if (ids.isEmpty) return [];

  final uniqueIds = ids.toSet().toList();

  final firestore = FirebaseFirestore.instance
      .collection('users')
      .doc(_userId)
      .collection('meals');

  // Firestore whereIn supports up to 30 values per query.
  final chunks = <List<String>>[];

  for (var i = 0; i < uniqueIds.length; i += 30) {
    chunks.add(
      uniqueIds.skip(i).take(30).toList(),
    );
  }

  final snapshots = await Future.wait(
    chunks.map(
      (chunk) => firestore
          .where(FieldPath.documentId, whereIn: chunk)
          .get(),
    ),
  );

  final meals = snapshots
      .expand((snapshot) => snapshot.docs)
      .map((doc) => Meal.fromFirebaseJson({
            'id': doc.id,
            ...doc.data(),
          }))
      .toList();

  // Restore the original ID order.
  final mealsById = {
    for (final meal in meals) meal.mealDocumentId: meal,
  };

  return uniqueIds
      .where((id) => mealsById.containsKey(id))
      .map((id) => mealsById[id]!)
      .toList();
}