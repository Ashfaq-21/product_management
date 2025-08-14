import 'package:flutter/material.dart';

Future<double?> showQuantityDialog(BuildContext context,
    {double? initialQuantity}) async {
  final controller =
      TextEditingController(text: initialQuantity?.toString() ?? '1');
  return showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      title: const Row(
        children: [
          // Icon(Icons.edit, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text(
            'Enter Quantity',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Material(
              color: Colors.blueAccent.withOpacity(0.1),
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(Icons.remove, color: Colors.blueAccent),
                splashRadius: 24,
                onPressed: () {
                  double current = double.tryParse(controller.text) ?? 1;
                  if (current > 1) {
                    controller.text = (current - 1).toString();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 120,
              child: TextField(
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:const BorderSide(color: Colors.blueAccent),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.blueAccent.withOpacity(0.1),
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.blueAccent),
                splashRadius: 24,
                onPressed: () {
                  double current = double.tryParse(controller.text) ?? 1;
                  controller.text = (current + 1).toString();
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.pop(context, null),
          icon: const Icon(Icons.close, color: Colors.redAccent),
          label:
              const Text('Cancel', style: TextStyle(color: Colors.redAccent)),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final value = double.tryParse(controller.text);
            Navigator.pop(context, value ?? initialQuantity ?? 1.0);
          },
          icon: const Icon(Icons.check, color: Colors.white),
          label: const Text('OK', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
