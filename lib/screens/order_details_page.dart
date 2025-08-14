import 'package:flutter/material.dart';
import 'package:product_management/database/db_helper.dart';
import 'package:product_management/models/order.dart';
import 'package:product_management/models/product.dart';
import 'package:product_management/screens/scan_checkout_page.dart';
import 'package:product_management/widgets/custom_widgets.dart';

class OrderDetailsPage extends StatefulWidget {
  final String orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  Order? order;
  Map<String, Product> products = {};

  @override
  void initState() {
    super.initState();
    loadOrder();
  }

  Future<void> loadOrder() async {
    final fetchedOrder = await DBHelper.getOrder(widget.orderId);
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

  Future<void> updateStatus(String status) async {
    await DBHelper.updateOrderStatus(widget.orderId, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order marked as $status')),
    );
    loadOrder();
  }

  Future<void> updateQuantity(OrderItem item) async {
    showQuantityDialog(context, initialQuantity: item.quantity).then((quantity) async {
      if (quantity != null && quantity >= 0) {
        if (quantity == 0) {
          // Remove item from order
          await DBHelper.database().then((db) => db.delete(
                'order_items',
                where: 'orderId = ? AND barcode = ?',
                whereArgs: [widget.orderId, item.barcode],
              ));
        } else {
          // Update item quantity
          await DBHelper.database().then((db) => db.update(
                'order_items',
                {'quantity': quantity},
                where: 'orderId = ? AND barcode = ?',
                whereArgs: [widget.orderId, item.barcode],
              ));
        }
        // Recalculate total
        final updatedOrder = await DBHelper.getOrder(widget.orderId);
        if (updatedOrder != null) {
          final newTotal = updatedOrder.items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
          await DBHelper.updateOrderTotal(widget.orderId, newTotal);
        }
        loadOrder();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (order!.status == 'pending')
            TextButton(
              onPressed: () => updateStatus('paid'),
              child: const Text('Mark as Paid', style: TextStyle(color: Colors.white)),
            ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScanCheckoutPage(orderId: order!.id),
                ),
              ).then((_) => loadOrder());
            },
            child: const Text('Add Items', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Total: ₹${order!.total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.black),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Status: ${order!.status.toUpperCase()}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: order!.status == 'paid' ? Colors.green : Colors.orange,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: order!.items.map((item) {
                final product = products[item.barcode];
                return Card(
                  child: ListTile(
                    title: Text(product?.name ?? 'Unknown Product'),
                    subtitle: Text('Category: ${product?.category ?? 'N/A'}'),
                    trailing: Text('₹${(item.price).toStringAsFixed(2)} x ${item.quantity.toInt()}'),
                    onTap: order!.status == 'pending' ? () => updateQuantity(item) : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}