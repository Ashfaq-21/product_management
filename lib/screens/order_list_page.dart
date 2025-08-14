import 'package:flutter/material.dart';
import 'package:product_management/models/order.dart';
import '../database/db_helper.dart';
import 'order_details_page.dart';

class FilteredListPage extends StatefulWidget {
  const FilteredListPage({super.key});

  @override
  State<FilteredListPage> createState() => _FilteredListPageState();
}

class _FilteredListPageState extends State<FilteredListPage> {
  String selectedStatus = 'paid';
  List<Order> orders = [];

  Future<void> loadOrders() async {
    final all = await DBHelper.getOrdersByStatus(selectedStatus);
    setState(() {
      orders = all;
    });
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
        title: const Text('Order List'),
        actions: [
          Padding(
  padding: const EdgeInsets.only(right: 8.0),
  child: DropdownButtonHideUnderline(
    child: DropdownButton<String>(
      value: selectedStatus,
      borderRadius: BorderRadius.circular(8),
      dropdownColor: Colors.white,
      selectedItemBuilder: (context) => ['paid', 'pending'].map((status) {
        return Center(
          child: Text(
            status.capitalize(),
            style: const TextStyle(color: Colors.white),
          ),
        );
      }).toList(),
      style: const TextStyle(color: Colors.black),
      iconEnabledColor: Colors.white,
      items: ['paid', 'pending']
          .map((status) => DropdownMenuItem(
                value: status,
                child: Text(status.capitalize()),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value!;
        });
        loadOrders();
      },
    ),
  ),
),

          const SizedBox(width: 16),
        ],
      ),
      body: orders.isEmpty
          ? Center(child: Text('No $selectedStatus orders'))
          : Padding(
              padding: const EdgeInsets.fromLTRB(0, 2, 0,0) ,
              child: ListView.separated(
                itemCount: orders.length,
                itemBuilder: (_, i) {
                  final order = orders[i];
                  return ListTile(
                    title: Text('Order #${order.id.substring(0, 8)}'),
                    subtitle: Text(
                        'Total: ₹${order.total.toStringAsFixed(2)} | Items: ${order.items.length}'),
                    // trailing: Card(
                    //   color: order.status == 'paid' ? Colors.green : Colors.orange,
                    //   child: Padding(
                    //     padding: const EdgeInsets.all(8.0),
                    //     child: Text(
                    //       order.status.toUpperCase(),
                    //       style: const TextStyle(
                    //         fontWeight: FontWeight.bold,
                    //         fontSize: 16,
                    //         color: Colors.white,
                    //       ),
                    //     ),
                    //   ),
                    // )
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailsPage(orderId: order.id),
                        ),
                      ).then((_) => loadOrders());
                    },
                  );
                },
                separatorBuilder: (_, __) => Divider(
                  color: Colors.grey.shade300,
                  height: 2,
                ),
              ),
            ),
    );
  }
}

extension on String {
  String capitalize() => this[0].toUpperCase() + substring(1);
}
