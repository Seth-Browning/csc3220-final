import 'package:flutter/material.dart';

class GroceryItemTile extends StatefulWidget {
  GroceryItemTile({
    super.key,
    required this.itemName,
    required this.itemQuantity,
    required this.quantityLabel,
    this.isChecked = false,
  });

  final String itemName;
  final int itemQuantity;
  final String quantityLabel;
  bool isChecked;

  @override
  State<GroceryItemTile> createState() => _GroceryItemTileState();
}

class _GroceryItemTileState extends State<GroceryItemTile> {

  bool _isChecked = false;
  late String _itemName;
  late int _itemQuantity;
  late String _quantityLabel;

  @override
  void initState() {
    super.initState();

    _isChecked = widget.isChecked;
    _itemName = widget.itemName;
    _itemQuantity = widget.itemQuantity;
    _quantityLabel = widget.quantityLabel;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(_itemName),
        subtitle: Text('$_itemQuantity $_quantityLabel'),
        trailing: Checkbox(value: _isChecked, onChanged: (newValue) {
          if (newValue == null) return;
          setState(() {
            _isChecked = newValue;
          });
        })
      ),
    );
  }
}
