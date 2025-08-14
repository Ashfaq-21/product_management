import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:barcode/barcode.dart';
import 'dart:math';

class BarcodePrintPage extends StatefulWidget {
  const BarcodePrintPage({super.key});

  @override
  State<BarcodePrintPage> createState() => _BarcodePrintPageState();
}

class _BarcodePrintPageState extends State<BarcodePrintPage> {
  final int count = 1;
  final TextEditingController barcodeCountController = TextEditingController();

  List<String> generateBarcodes(int count) {
    final random = Random();
    count = int.tryParse(barcodeCountController.text) ?? count;
    if (count <= 0 || count > 36) {
      checkforValidInput(barcodeCountController.text);
      return [];
    }
    return List.generate(count,
        (_) => 'BC${random.nextInt(1000000).toString().padLeft(6, '0')}');
  }

  Future<pw.Document> createPdf(List<String> codes) async {
    final pdf = pw.Document();
    final barcode = Barcode.code128();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Wrap(
            spacing: 25,
            runSpacing: 15,
            children: codes.map((code) {
              final image = barcode.toSvg(
                code,
                width: 200,
                height: 80,
              );
              return pw.Container(
                width: 100,
                height: 60,
                padding: const pw.EdgeInsets.all(4),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(code, style: const pw.TextStyle(fontSize: 8)),
                    pw.SvgImage(svg: image),
                  ],
                ),
              );
            }).toList(),
          )
        ],
      ),
    );

    return pdf;
  }

  void onPrintPressed(BuildContext context) async {
    final codes = generateBarcodes(count);
    final doc = await createPdf(codes);
    await Printing.layoutPdf(onLayout: (_) => doc.save());
  }

  void checkforValidInput(String value) {
    if (value.isEmpty || int.tryParse(value) == null || int.parse(value) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Value must be greater than 0')),
      );
    } else if (int.parse(value) > 36) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Value must be less than or equal to 36')),
      );
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text('Print Barcodes')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          const Align(
              alignment: Alignment.centerLeft,
              child: Text(
              'Enter number of barcodes to print (1-36):',
              style: TextStyle(fontSize: 16, color: Colors.black54,fontWeight: FontWeight.bold)
            ),
            ),
         
            const SizedBox(height: 10),
            SizedBox(
              child: TextField(
            controller: barcodeCountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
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
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => onPrintPressed(context),
              child: const Text('Print Barcodes'),
              
            ),
          ],
        ),
      ),
    ),
  );
}
}
