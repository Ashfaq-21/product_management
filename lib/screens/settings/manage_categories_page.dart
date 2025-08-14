import 'package:flutter/material.dart';
import 'package:product_management/database/db_helper.dart';

class ManageCategories extends StatefulWidget {
  @override
  _ManageCategoriesState createState() => _ManageCategoriesState();
}

class _ManageCategoriesState extends State<ManageCategories> {
  List<String> categories = [];
  final categoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await DBHelper.getCategories();
    setState(() {
      categories = cats;
    });
  }

  Future<void> _addCategory() async {
    if (categoryController.text.trim().isEmpty) return;
    try {
      final existingCategories = await DBHelper.getCategories();
      if (existingCategories.contains(categoryController.text.trim())) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Category "${categoryController.text.trim()}" already exists.'),
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      } else {
        await DBHelper.addCategory(categoryController.text.trim());
        categoryController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Category "${categoryController.text.trim()}" added successfully.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error checking categories: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    } finally {
      _loadCategories();
    }
    // _loadCategories();
  }

  Future<void> _deleteCategory(String name) async {
    try {
      await DBHelper.deleteCategory(name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "$name" deleted successfully.'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting category: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    } finally {
      _loadCategories();
    }
    // _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: categoryController,
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                    onPressed: _addCategory,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Categories',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: categories.isEmpty
                  ? const Center(child: Text('No categories added.'))
                  : ListView.separated(
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            title: Text(categories[index]),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteCategory(categories[index]),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
