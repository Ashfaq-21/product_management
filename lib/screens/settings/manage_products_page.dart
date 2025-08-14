import 'package:flutter/material.dart';
import 'package:product_management/screens/scan_assign_page.dart';
import 'package:product_management/screens/settings/edit_product_dialog.dart';
import '../../database/db_helper.dart';
import '../../models/product.dart';

class ManageProductsPage extends StatefulWidget {
  const ManageProductsPage({super.key});

  @override
  _ManageProductsPageState createState() => _ManageProductsPageState();
}

class _ManageProductsPageState extends State<ManageProductsPage> {
  List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final db = await DBHelper.database();
    final result = await db.query('products');
    setState(() {
      products = result.map((e) => Product.fromMap(e)).toList();
      isLoading = false;
    });
  }

  void _editProduct(Product product) async {
    final updated = await showDialog<Product>(
      context: context,
      builder: (context) => EditProductDialog(product: product),
    );
    if (updated != null) {
      await DBHelper.updateProduct(updated);
      _loadProducts();
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final db = await DBHelper.database();
      await db.delete('products',
          where: 'barcode = ?', whereArgs: [product.barcode]);
      _loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        backgroundColor: Colors.blue,
        elevation: 4,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(child: Text('No products found.'))
              : RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: ListView.separated(
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return Card(
                        elevation: 6,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: Colors.blue.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        color: Colors.blue.shade50,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 19,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.white),
                                    onPressed: () => _editProduct(p),
                                  ),
                                  const SizedBox(width: 5),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteProduct(p),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.qr_code,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Barcode: ${p.barcode}',
                                        style: const TextStyle(
                                            fontSize: 14, color: Colors.black87)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                          'MRP: ₹${p.mrp.toStringAsFixed(2)}'),
                                      backgroundColor: Colors.white,
                                      labelStyle: const TextStyle(
                                          fontSize: 13, color: Colors.black87),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      avatar: const Icon(Icons.discount,
                                          size: 16, color: Colors.orange),
                                      label: Text('${p.discount}%'),
                                      backgroundColor: Colors.white,
                                      labelStyle: const TextStyle(
                                          fontSize: 13, color: Colors.black87),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      avatar: const Icon(Icons.category,
                                          size: 16, color: Colors.purple),
                                      label: Text(p.category),
                                      backgroundColor: Colors.white,
                                      labelStyle: const TextStyle(
                                          fontSize: 13, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                          'Price: ₹${p.price.toStringAsFixed(2)}'),
                                      backgroundColor: Colors.white,
                                      labelStyle: const TextStyle(
                                          fontSize: 13, color: Colors.green),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const ScanAssignPage(),
            ),
          )
        },
        backgroundColor: Colors.blue,
        tooltip: 'Add Product (Coming Soon)',
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
