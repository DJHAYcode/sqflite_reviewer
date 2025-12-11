import 'package:flutter/material.dart';
import 'package:flutter_practice_app/dbhelper/dbhelper.dart';
import 'package:flutter_practice_app/model/item.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized;
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyScreen(),
    );
  }
}

class MyScreen extends StatefulWidget {
  const MyScreen({super.key});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  TextEditingController addItemCtrl = TextEditingController();
  List<Item> items = [];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  void loadItems() async {
    List<Map<String, dynamic>> data = await DbHelper.getItems();
    setState(() {
      items = data.map((e) => Item.fromMap(e)).toList();
    });
  }

  void add() async {
    if (addItemCtrl.text.isNotEmpty) {
      Item newItem = Item(item_name: addItemCtrl.text);

      int id = await DbHelper.insertItem(newItem.toMap());

      setState(() {
        items.add(Item(id: id, item_name: newItem.item_name));
        addItemCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My App (With Db and CRUD Operation)'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: addItemCtrl,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                label: Text('Add item'),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: add,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: Text('ADD'),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, index) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Dismissible(
                    key: ValueKey(items[index].id),
                    direction: DismissDirection.startToEnd,
                    onDismissed: (_) async {
                      await DbHelper.deleteItem(items[index].id!);
                      setState(() {
                        items.removeAt(index);
                      });
                    },
                    background: Container(
                      color: Colors.red,
                      padding: EdgeInsets.only(left: 20),
                      alignment: Alignment.centerLeft,
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        TextEditingController updateCtrl =
                            TextEditingController(text: items[index].item_name);

                        showDialog(
                          context: context,
                          builder: (_) {
                            return AlertDialog(
                              title: Text('Update Item'),
                              content: TextField(
                                controller: updateCtrl,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              actions: [
                                ElevatedButton(
                                  onPressed: () async {
                                    Item updated = Item(
                                      id: items[index].id,
                                      item_name: updateCtrl.text,
                                    );

                                    await DbHelper.updateItem(
                                      updated.toMap(),
                                      updated.id!,
                                    );

                                    setState(() {
                                      items[index] = updated;
                                    });

                                    Navigator.pop(context);
                                  },
                                  child: Text('Update'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Card(
                        child: ListTile(
                          title: Text(items[index].item_name ?? ''),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
