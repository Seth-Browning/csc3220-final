import 'package:csc322_starter_app/db_helpers/items.dart';
import 'package:flutter/material.dart';

class GroceryItemTile extends StatefulWidget {
  GroceryItemTile({
    super.key,
    required this.itemName,
    required this.itemQuantity,
    required this.quantityLabel,
    required this.dbDocId,
    this.isChecked = false,
  });

  final String itemName;
  final num itemQuantity;
  final String quantityLabel;
  bool isChecked;
  final String dbDocId;

  @override
  State<GroceryItemTile> createState() => _GroceryItemTileState();
}

class _GroceryItemTileState extends State<GroceryItemTile> {
  bool _isChecked = false;
  late String _itemName;
  late num _itemQuantity;
  late String _quantityLabel;
  late String _dbDocId;

  @override
  void initState() {
    super.initState();

    _isChecked = widget.isChecked;
    _itemName = widget.itemName;
    _itemQuantity = widget.itemQuantity;
    _quantityLabel = widget.quantityLabel;
    _dbDocId = widget.dbDocId;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(_dbDocId),
      confirmDismiss: (direction) async {
        try {
          await deleteGroceryStoreItem(_dbDocId);
          return true;
        } catch (e) {
          return false;
        }
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          title: Text(_itemName),
          subtitle: Text(
            '${(_itemQuantity * 100).truncate() / 100.0} $_quantityLabel',
          ),
          trailing: Checkbox(
            value: _isChecked,
            onChanged: (newValue) {
              if (newValue == null) return;
              setState(() {
                _isChecked = newValue;
                setGroceryItemPurchaseState(_dbDocId, newValue);
              });
            },
          ),
        ),
      ),
    );
  }
}
