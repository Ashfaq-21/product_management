import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/product.dart';
import '../database/db_helper.dart';

class ScanAssignPage extends StatefulWidget {
  const ScanAssignPage({super.key});

  @override
  _ScanAssignPageState createState() => _ScanAssignPageState();
}

class _ScanAssignPageState extends State<ScanAssignPage> {
  String? scannedCode;
  final _formKey = GlobalKey<FormState>();
  // final AudioPlayer _audioPlayer = AudioPlayer();

  final nameController = TextEditingController();
  final mrpController = TextEditingController();
  final discountController = TextEditingController();
  final priceController = TextEditingController();
  final categoryController = TextEditingController();
  List<String> categories = [];
  List<double> discounts = [];

  @override
  void initState() {
    super.initState();
    mrpController.addListener(_updatePrice);
    discountController.addListener(_updatePrice);
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final cats = await DBHelper.getCategories();
    final discs = await DBHelper.getDiscounts();
    setState(() {
      categories = cats;
      discounts = discs;
    });
  }

  bool isScanned = false;

  void onBarcodeScanned(String code) {
    if (!isScanned) {
      setState(() {
        scannedCode = code;
        isScanned = true;
      });
    }
  }

  Future<void> saveProduct() async {
    if (_formKey.currentState!.validate() && scannedCode != null) {
      final product = Product(
        barcode: scannedCode!,
        name: nameController.text,
        mrp: double.parse(mrpController.text),
        discount: discountController.text.isEmpty
            ? 0.0
            : double.parse(discountController.text),
        price: double.parse(priceController.text),
        category: categoryController.text,
      );

      await DBHelper.insertProduct(product);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Product saved!')));

      setState(() {
        isScanned = false;
        scannedCode = null;
        nameController.clear();
        mrpController.clear();
        discountController.clear();
        priceController.clear();
        categoryController.clear();
      });
    }
  }

  @override
  void dispose() {
    mrpController.removeListener(_updatePrice);
    discountController.removeListener(_updatePrice);
    nameController.dispose();
    mrpController.dispose();
    discountController.dispose();
    priceController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  void _updatePrice() {
    final mrp = double.tryParse(mrpController.text) ?? 0.0;
    final discount = double.tryParse(discountController.text) ?? 0.0;
    final price = mrp - (mrp * discount / 100);
    priceController.text = price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan and Assign')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!isScanned)
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 300,
                    width: double.infinity,
                    child: MobileScanner(
                      onDetect: (barcodeCapture) async {
                        // await _audioPlayer.play(AssetSource('sounds/beep.mp3'));
                        final code = barcodeCapture.barcodes.first.rawValue;
                        if (code != null) onBarcodeScanned(code);
                      },
                      scanWindow: Rect.fromLTWH(
                        MediaQuery.of(context).size.width * 0.2,
                        100,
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
            if (scannedCode != null)
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text('Scanned: $scannedCode',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.black)),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                        validator: (v) => v!.isEmpty ? 'Enter name' : null),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: mrpController,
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
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Enter MRP' : null),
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
                    TextFormField(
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
                        readOnly: true,
                        validator: (v) => v!.isEmpty ? 'Enter price' : null),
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
                    const SizedBox(height: 10),
                    ElevatedButton(
                        onPressed: saveProduct,
                        child: const Text('Save Product')),
                    // TextButton(
                    //     onPressed: () => setState(() => isScanned = false),
                    //     child: const Text('Scan Another')),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
