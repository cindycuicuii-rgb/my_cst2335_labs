import 'package:flutter/material.dart';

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

  List<String> items = [];
  List<String> quantities = [];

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
              onPressed: () {
                setState(() {
                  items.add(itemController.text);
                  quantities.add(quantityController.text);

                  itemController.text = "";
                  quantityController.text = "";
                });
              },
              child: const Text("Add"),
            ),
          ],
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(
            child: Text("There are no items in the list"),
          )
              : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, rowNum) {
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
                            onPressed: () {
                              setState(() {
                                items.removeAt(rowNum);
                                quantities.removeAt(rowNum);
                              });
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
                      "${rowNum + 1}: ${items[rowNum]}  quantity: ${quantities[rowNum]}",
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
        backgroundColor: Colors.purple[100],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListPage(),
      ),
    );
  }
}