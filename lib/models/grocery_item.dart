

class GroceryItem {
  String _uid = "";
  String _itemName = "";
  double _quantity = 0;

  GroceryItem(this._uid, this._itemName, this._quantity);
  GroceryItem.empty() {
    _uid = "";
    _itemName = "";
    _quantity = 0;
  }

  GroceryItem.defFromJsonDbObject(Map<String, dynamic> jsonObject, String firebaseUid) {
    uid = firebaseUid;
    itemName = jsonObject["item_name"] ?? "";
    quantity = jsonObject["quantity"] ?? 0;
  }

  set uid(String value) => _uid = value;
  set itemName(String value) => _itemName = value;
  set quantity(double quantity) => _quantity = quantity;

  String get uid => _uid;
  String get itemName => _itemName;
  double get quantity => _quantity;
}