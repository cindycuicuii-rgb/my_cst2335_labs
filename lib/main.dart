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

  ShoppingItem? selectedItem;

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
      selectedItem = null;
    });
  }

  Widget listPage() {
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

              return ListTile(
                title: Text(
                  "${rowNum + 1}: ${item.itemName}  quantity: ${item.quantity}",
                ),
                onTap: () {
                  setState(() {
                    selectedItem = item;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget detailsPage() {
    if (selectedItem == null) {
      return const Center(
        child: Text(
          "Select an item",
          style: TextStyle(fontSize: 20),
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Item: ${selectedItem!.itemName}",
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 10),
          Text(
            "Quantity: ${selectedItem!.quantity}",
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 10),
          Text(
            "Database ID: ${selectedItem!.id}",
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                selectedItem = null;
              });
            },
            child: const Text("Close"),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              deleteItem(selectedItem!);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Widget reactiveLayout() {
    var size = MediaQuery.of(context).size;
    var height = size.height;
    var width = size.width;

    if ((width > height) && (width > 720)) {
      return Row(
        children: [
          Expanded(
            child: listPage(),
          ),
          const VerticalDivider(),
          Expanded(
            child: detailsPage(),
          ),
        ],
      );
    } else {
      if (selectedItem == null) {
        return listPage();
      } else {
        return detailsPage();
      }
    }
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
        child: reactiveLayout(),
      ),
    );
  }
}