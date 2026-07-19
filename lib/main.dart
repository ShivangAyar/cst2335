// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p; // Prefixed with 'as p' to resolve the BuildContext conflict

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFFFFDFE),
        body: SafeArea(
          child: ListPage(),
        ),
      ),
    );
  }
}

// ==========================================
// DATABASE ACCESS LAYER (DAO / HELPER)
// ==========================================
class ShoppingDatabaseHelper {
  static final ShoppingDatabaseHelper instance = ShoppingDatabaseHelper._init();
  static Database? _database;

  ShoppingDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shopping.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath); // Fixed conflict using p.join

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertItem(Map<String, String> item) async {
    final db = await instance.database;
    return await db.insert('items', item);
  }

  Future<List<Map<String, dynamic>>> fetchAllItems() async {
    final db = await instance.database;
    return await db.query('items', orderBy: 'id ASC');
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

// ==========================================
// REQUIRED LAB FUNCTION
// ==========================================
// ignore: non_constant_identifier_names
Widget ListPage() {
  return const ShoppingListWidget();
}

class ShoppingListWidget extends StatefulWidget {
  const ShoppingListWidget({super.key});

  @override
  State<ShoppingListWidget> createState() => _ShoppingListWidgetState();
}

class _ShoppingListWidgetState extends State<ShoppingListWidget> {
  List<Map<String, dynamic>> _shoppingList = [];

  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  Future<void> _refreshItems() async {
    final data = await ShoppingDatabaseHelper.instance.fetchAllItems();
    if (!mounted) return;
    setState(() {
      _shoppingList = data;
    });
  }

  Future<void> _addItem() async {
    final String itemName = _itemController.text.trim();
    final String itemQuantity = _quantityController.text.trim();

    if (itemName.isNotEmpty && itemQuantity.isNotEmpty) {
      final newItem = {
        'name': itemName,
        'quantity': itemQuantity,
      };

      await ShoppingDatabaseHelper.instance.insertItem(newItem);
      _itemController.clear();
      _quantityController.clear();
      _refreshItems();
    }
  }

  void _showDeleteDialog(int index) {
    final targetItem = _shoppingList[index];

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: Text('Are you sure you want to delete "${targetItem['name']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () async {
                await ShoppingDatabaseHelper.instance.deleteItem(targetItem['id']);

                if (!mounted) return;
                Navigator.of(context).pop();

                _refreshItems();
              },
              child: const Text('Yes', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 4,
                child: TextField(
                  controller: _itemController,
                  decoration: const InputDecoration(
                    hintText: 'Type the item here',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 4,
                child: TextField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    hintText: 'Type the quantity here',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 3,
                child: TextButton(
                  onPressed: _addItem,
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF3EFFF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Color(0xFFE2DBF5)),
                    ),
                  ),
                  child: const Text(
                    'Click here',
                    style: TextStyle(color: Color(0xFF6F5EAA), fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Expanded(
            child: _shoppingList.isEmpty
                ? const Center(
              child: Text(
                'There are no items in the list',
                style: TextStyle(fontSize: 15, color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            )
                : ListView.builder(
              itemCount: _shoppingList.length,
              itemBuilder: (context, index) {
                final item = _shoppingList[index];
                return GestureDetector(
                  onLongPress: () => _showDeleteDialog(index),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text(
                      '${index + 1}: ${item['name']}  quantity: ${item['quantity']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF333333),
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
