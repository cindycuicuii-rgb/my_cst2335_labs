import 'package:floor/floor.dart';

@entity
class ShoppingItem {
  @primaryKey
  final int id;

  final String itemName;
  final String quantity;

  ShoppingItem(this.id, this.itemName, this.quantity);
}