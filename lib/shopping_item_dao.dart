import 'package:floor/floor.dart';
import 'shopping_item.dart';

@dao
abstract class ShoppingItemDao {
  @Query('SELECT * FROM ShoppingItem')
  Future<List<ShoppingItem>> getAllShoppingItems();

  @insert
  Future<void> insertShoppingItem(ShoppingItem item);

  @delete
  Future<void> deleteShoppingItem(ShoppingItem item);
}