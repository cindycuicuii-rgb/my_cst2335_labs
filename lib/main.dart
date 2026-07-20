import 'package:flutter/material.dart';

import 'app_database.dart';
import 'shopping_item.dart';
import 'shopping_item_dao.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController itemController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  List<ShoppingItem> shoppingItems = [];

  late AppDatabase database;
  late ShoppingItemDao shoppingItemDao;

  int nextId = 1;

  @override
  void initState() {
    super.initState();
    openDatabase();
  }

  void openDatabase() async {
    database = await $FloorAppDatabase
        .databaseBuilder('shopping_database.db')
        .build();

    shoppingItemDao = database.shoppingItemDao;

    List<ShoppingItem> savedItems =
    await shoppingItemDao.getAllShoppingItems();

    setState(() {
      shoppingItems = savedItems;

      for (ShoppingItem item in shoppingItems) {
        if (item.id >= nextId) {
          nextId = item.id + 1;
        }
      }
    });
  }

  void addItem() async {
    String itemName = itemController.text;
    String quantity = quantityController.text;

    if (itemName.isNotEmpty && quantity.isNotEmpty) {
      ShoppingItem newItem =
      ShoppingItem(nextId, itemName, quantity);

      await shoppingItemDao.insertShoppingItem(newItem);

      setState(() {
        shoppingItems.add(newItem);
        nextId++;
      });

      itemController.text = "";
      quantityController.text = "";
    }
  }

  Future<void> deleteItem(ShoppingItem item) async {
    await shoppingItemDao.deleteShoppingItem(item);

    setState(() {
      shoppingItems.remove(item);
    });
  }

  Widget ListPage() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Type the item here",
                ),
              ),
            ),
            Expanded(
              child: TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Type the quantity here",
                ),
              ),
            ),
            ElevatedButton(
              onPressed: addItem,
              child: const Text("Add"),
            ),
          ],
        ),
        Expanded(
          child: shoppingItems.isEmpty
              ? const Center(
            child: Text("There are no items in the list"),
          )
              : ListView.builder(
            itemCount: shoppingItems.length,
            itemBuilder: (context, rowNum) {
              ShoppingItem item = shoppingItems[rowNum];

              return GestureDetector(
                onLongPress: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text("Delete item"),
                        content: const Text(
                          "Do you want to delete this item?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("No"),
                          ),
                          TextButton(
                            onPressed: () async {
                              await deleteItem(item);
                              Navigator.pop(context);
                            },
                            child: const Text("Yes"),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Center(
                    child: Text(
                      "${rowNum + 1}: ${item.itemName}  quantity: ${item.quantity}",
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flutter Demo Home Page"),
        backgroundColor: Colors.purpleAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListPage(),
      ),
    );
  }
}