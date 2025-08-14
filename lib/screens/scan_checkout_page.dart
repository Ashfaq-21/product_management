import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:product_management/models/order.dart';
import 'package:product_management/widgets/custom_widgets.dart';
import '../database/db_helper.dart';
import '../models/product.dart';
import 'package:uuid/uuid.dart';

class ScanCheckoutPage extends StatefulWidget {
  final String? orderId;

  const ScanCheckoutPage({super.key, this.orderId});

  @override
  State<ScanCheckoutPage> createState() => _ScanCheckoutPageState();
}

class _ScanCheckoutPageState extends State<ScanCheckoutPage> {
  final Map<String, Product> scannedProducts = {};
  final Map<String, double> productQuantities = {};
  bool isScannerActive = true;
  Order? existingOrder;
  String orderId = '';

  @override
  void initState() {
    super.initState();
    orderId = widget.orderId ?? Uuid().v4();
    if (widget.orderId != null) {
      loadExistingOrder();
    }
  }

  Future<void> loadExistingOrder() async {
    if (widget.orderId != null) {
      final order = await DBHelper.getOrder(widget.orderId!);
      if (order != null) {
        setState(() {
          existingOrder = order;
          for (var item in order.items) {
            DBHelper.getProduct(item.barcode).then((product) {
              if (product != null) {
                setState(() {
                  scannedProducts[item.barcode] = product;
                  productQuantities[item.barcode] = item.quantity;
                });
              }
            });
          }
        });
      }
    }
  }

  void onBarcodeScanned(String code) async {
    if (scannedProducts.containsKey(code)) {
      // If product already scanned, prompt to update quantity
      showQuantityDialog(context, initialQuantity: productQuantities[code]!).then((quantity) {
        if (quantity != null && quantity > 0) {
          setState(() {
            productQuantities[code] = quantity;
          });
        } else if (quantity == 0) {
          setState(() {
            scannedProducts.remove(code);
            productQuantities.remove(code);
          });
        }
      });
      return;
    }
    showQuantityDialog(context).then((quantity) async {
      if (quantity == null || quantity <= 0) return;
      setState(() {
        productQuantities[code] = quantity;
      });
      final product = await DBHelper.getProduct(code);
      if (product != null) {
        setState(() {
          scannedProducts[code] = product;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product not found for $code')),
        );
      }
    });
  }

  double getTotalPrice() {
    return scannedProducts.entries.fold(0.0, (sum, entry) {
      return sum + (entry.value.price * (productQuantities[entry.key] ?? 1.0));
    });
  }

  Future<void> markOrderAs(String status) async {
    final items = scannedProducts.entries.map((entry) {
      return OrderItem(
        orderId: orderId,
        barcode: entry.key,
        quantity: productQuantities[entry.key] ?? 1.0,
        price: entry.value.price,
      );
    }).toList();

    final order = Order(
      id: orderId,
      status: status,
      total: getTotalPrice(),
      items: items,
      createdAt: DateTime.now(),
    );

    await DBHelper.insertOrder(order);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order marked as $status')),
    );
    setState(() {
      scannedProducts.clear();
      productQuantities.clear();
      isScannerActive = true;
      orderId = Uuid().v4(); // Generate new orderId for next order
    });
    Navigator.pop(context); // Return to previous page to refresh order list
  }

  void updateQuantity(String barcode) {
    showQuantityDialog(context, initialQuantity: productQuantities[barcode]!).then((quantity) {
      if (quantity != null) {
        setState(() {
          if (quantity > 0) {
            productQuantities[barcode] = quantity;
          } else {
            scannedProducts.remove(barcode);
            productQuantities.remove(barcode);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan and Checkout')),
      body: Column(
        children: [
          if (isScannerActive)
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 250,
                  child: MobileScanner(
                    onDetect: (barcode) async {
                      final code = barcode.barcodes.first.rawValue;
                      if (code != null) onBarcodeScanned(code);
                    },
                    scanWindow: Rect.fromLTWH(
                      MediaQuery.of(context).size.width * 0.2,
                      50,
                      MediaQuery.of(context).size.width * 0.6,
                      150,
                    ),
                  ),
                ),
                Container(
                  height: 150,
                  width: MediaQuery.of(context).size.width * 0.6,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                ),
              ],
            ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Order ID: ${orderId.substring(0, 8)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: scannedProducts.entries.map((entry) {
                final product = entry.value;
                final quantity = productQuantities[entry.key] ?? 1.0;
                return Card(
                  child: ListTile(
                    title: Text('${product.name} x ${quantity.toInt()}'),
                    subtitle: Text('Category: ${product.category}'),
                    trailing: Text('Price: ₹${(product.price * quantity).toStringAsFixed(2)}'),
                    onTap: () => updateQuantity(entry.key),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Total: ₹${getTotalPrice().toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => markOrderAs('paid'),
                child: const Text('Mark as Paid'),
              ),
              ElevatedButton(
                onPressed: () => markOrderAs('pending'),
                child: const Text('Mark as Pending'),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}