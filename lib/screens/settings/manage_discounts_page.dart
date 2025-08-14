import 'package:flutter/material.dart';
import 'package:product_management/database/db_helper.dart';

class ManageDiscounts extends StatefulWidget {
  const ManageDiscounts({super.key});

  @override
  _ManageDiscountsState createState() => _ManageDiscountsState();
}

class _ManageDiscountsState extends State<ManageDiscounts> {
  List<double> discounts = [];
  final discountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDiscounts();
  }

  Future<void> _loadDiscounts() async {
    final discs = await DBHelper.getDiscounts();
    setState(() {
      discounts = discs;
    });
  }

  Future<void> _addDiscount() async {
    final val = double.tryParse(discountController.text.trim());
    if (val == null) return;
    await DBHelper.addDiscount(val);
    discountController.clear();
    _loadDiscounts();
  }

  Future<void> _deleteDiscount(double percent) async {
    await DBHelper.deleteDiscount(percent);
    _loadDiscounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Discounts')),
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
                        style: const TextStyle(fontSize: 16,color: Colors.black),
                        controller: discountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Add Discount %',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Add'),
                      onPressed: _addDiscount,
                    ),
                  ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Discounts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.black),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: discounts.isEmpty
                  ? const Center(child: Text('No discounts added.'))
                  : ListView.separated(
                      itemCount: discounts.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            title: Text('${discounts[index].toStringAsFixed(0)}%'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteDiscount(discounts[index]),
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
