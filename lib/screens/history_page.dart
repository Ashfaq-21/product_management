import 'package:flutter/material.dart';
import 'package:product_management/database/db_helper.dart';
import 'package:product_management/models/order.dart';
import 'package:product_management/models/product.dart';

class HistoryPage extends StatefulWidget{
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Order> orders = [];
    Order? order;
  Map<String, Product> products = {};
  String selectedStatus = 'paid';

Future<void> loadOrders() async {
    final all = await DBHelper.getOrdersByStatus(selectedStatus);
    setState(() {
      orders = all;
    });
  }

  Future<void> loadOrder(orderId) async {
    final fetchedOrder = await DBHelper.getOrder(orderId);
    if (fetchedOrder != null) {
      final fetchedProducts = <String, Product>{};
      for (var item in fetchedOrder.items) {
        final product = await DBHelper.getProduct(item.barcode);
        if (product != null) {
          fetchedProducts[item.barcode] = product;
        }
      }
      setState(() {
        order = fetchedOrder;
        products = fetchedProducts;
      });
    }
  }

  Future<void> showDetailsDialog(BuildContext context, orderId) async {
  await loadOrder(orderId);
  if (order == null) return;
                // final product = products[orders.firstWhere((o) => o.id == orderId).items.first.barcode];

  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Order Details'),
        content:  Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: order!.items.map((item) {
                final product = products[item.barcode];
                return Card(
                  child: ListTile(
                    title: Text(product?.name ?? 'Unknown Product'),
                    subtitle: Text('Category: ${product?.category ?? 'N/A'}'),
                    trailing: Text('₹${(item.price).toStringAsFixed(2)} x ${item.quantity.toInt()}'),
                  ),
                );
              }).toList(),
            ),
          ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close'),
          ),
        ],
      );
    },
  );
}
  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: orders.isEmpty
          ? Center(child: Text('No $selectedStatus orders'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final order = orders[i];
                return ListTile(
                  title: Text('Order #${order.id.substring(0, 8)}'),
                  subtitle: Text('Total: ₹${order.total.toStringAsFixed(2)} | Items: ${order.items.length}'),
                  // trailing: Text(
                  //   order.status.toUpperCase(),
                  //   style: TextStyle(
                  //     fontWeight: FontWeight.bold,
                  //     fontSize: 16,
                  //     color: order.status == 'paid' ? Colors.green : Colors.orange,
                  //   ),
                  // ),
                  trailing: Card(
                    color: order.status == 'paid' ? Colors.green : Colors.orange,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        order.status.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  onTap: () {
                    showDetailsDialog(
                      context,
                      order.id,
                    );
                  },
                );
              },
            ),
    );
  }
}