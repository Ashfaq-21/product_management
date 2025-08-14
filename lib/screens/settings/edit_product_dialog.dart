import 'package:flutter/material.dart';
import '../../database/db_helper.dart';
import '../../models/product.dart';

class EditProductDialog extends StatefulWidget {
  final Product product;
  const EditProductDialog({required this.product});

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  late TextEditingController nameController;
  late TextEditingController mrpController;
  late TextEditingController discountController;
  late TextEditingController priceController;
  late TextEditingController categoryController;
  List<String> categories = [];
  List<double> discounts = [];
  @override
  void initState() {
    super.initState();
    _loadDropdownData();
    nameController = TextEditingController(text: widget.product.name);
    mrpController = TextEditingController(text: widget.product.mrp.toString());
    discountController =
        TextEditingController(text: widget.product.discount.toString());
    priceController =
        TextEditingController(text: widget.product.price.toString());
    categoryController = TextEditingController(text: widget.product.category);
  }

  Future<void> _loadDropdownData() async {
    final cats = await DBHelper.getCategories();
    final discs = await DBHelper.getDiscounts();
    setState(() {
      categories = cats;
      discounts = discs;
    });
  }

  void _updatePrice() {
    final mrp = double.tryParse(mrpController.text) ?? 0.0;
    final discount = double.tryParse(discountController.text) ?? 0.0;
    final price = mrp - (mrp * discount / 100);
    priceController.text = price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Product'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.blue,
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
                controller: nameController,
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: InputDecoration(
                  labelText: 'MRP',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
                controller: mrpController,
                keyboardType: TextInputType.number,
                onChanged: (_) => _updatePrice(),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                  items: discounts
                      .map((d) => DropdownMenuItem<String>(
                            value: d.toString(),
                            child: Text('${d.toStringAsFixed(0)}%'),
                          ))
                      .toList(),
                  decoration: InputDecoration(
                    labelText: 'Discount %',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) {
                    discountController.text = value!;
                    _updatePrice();
                  },
                  value: discountController.text.isEmpty
                      ? null
                      : discountController.text,
                  hint: const Text('Select Discount %')),
              const SizedBox(height: 10),
              TextField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
                keyboardType: TextInputType.number,
                // readOnly: true,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                  items: categories
                      .map((cat) => DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) {
                    categoryController.text = value!;
                  },
                  value: categoryController.text.isEmpty
                      ? null
                      : categoryController.text,
                  hint: const Text('Select Category')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final updated = widget.product.copyWith(
              name: nameController.text,
              mrp: double.tryParse(mrpController.text) ?? 0.0,
              discount: double.tryParse(discountController.text) ?? 0.0,
              price: double.tryParse(priceController.text) ?? 0.0,
              category: categoryController.text,
            );
            Navigator.of(context).pop(updated);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
