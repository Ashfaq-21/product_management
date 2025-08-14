import 'package:flutter/material.dart';
import 'package:product_management/screens/settings/manage_products_page.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'manage_categories_page.dart';
import 'manage_discounts_page.dart';
import 'package:product_management/widgets/confirmation_dialog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {});
  }

  Future<void> deleteDatabaseFile() async {
    final dbPath = await getDatabasesPath();
    final pathToDb = path.join(dbPath, 'products.db');
    await deleteDatabase(pathToDb);
  }

  // Future<void> _confirmClearData(BuildContext context) async {
  //   final confirmed = await showDialog<bool>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Confirm Clear Data'),
  //       content: const Text(
  //           'Are you sure you want to clear all data? This action cannot be undone.'),
  //       actions: [
  //         TextButton(
  //           child: const Text('Cancel'),
  //           onPressed: () => Navigator.of(context).pop(false),
  //         ),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.red,
  //           ),
  //           child: const Text('Clear'),
  //           onPressed: () => Navigator.of(context).pop(true),
  //         ),
  //       ],
  //     ),
  //   );
  //   if (confirmed == true) {
  //     await deleteDatabaseFile();
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Database cleared')),
  //       );
  //     }
  //   }
  // }

  //sync data with server
  Future<void> syncDataToServer(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: "Sync Data",
      content: "Manually sync data with server ?",
      confirmText: "Sync",
      cancelText: "Cancel",
      confirmColor: Colors.blue,
    );

    if (confirmed == true) {
      // Simulate a network request
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      _showSyncSuccessMessage(context);
    }
  }

  void _showSyncSuccessMessage(BuildContext context) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data synced with server')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Preferences',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            // Card(
            //   child: ListTile(
            //     leading:const Icon(Icons.color_lens, color: Colors.white),
            //     title: const Text('Change Theme'),
            //     onTap: () {
            //       // Implement theme change functionality
            //     },
            //   ),
            // ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory, color: Colors.white),
                title: const Text('Manage Products'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ManageProductsPage(),
                    ),
                  );
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.category_sharp, color: Colors.white),
                title: const Text('Manage categories'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ManageCategories(),
                    ),
                  );
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.discount_sharp, color: Colors.white),
                title: const Text('Manage Discounts'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ManageDiscounts(),
                    ),
                  );
                },
              ),
            ),
            // const SizedBox(height: 24),
            // const Text(
            //   'App Info',
            //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            // ),
            // const SizedBox(height: 8),
            // Card(
            //   child: ListTile(
            //     leading:const Icon(Icons.info_outline, color: Colors.white),
            //     title: const Text('About'),
            //     onTap: () {
            //       // Show about dialog or page
            //       showAboutDialog(
            //         context: context,
            //         applicationName: 'Product Management',
            //         applicationVersion: '1.0.0',
            //         applicationLegalese: '© 2024 Devbee I',
            //       );
            //     },
            //   ),
            // ),
            const SizedBox(height: 24),
            const Text(
              'Data ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.red[50],
              child: ListTile(
                leading:const Icon(Icons.sync, color: Colors.white),
                title: const Text('Sync data', style: TextStyle(color: Colors.white)),
                onTap: () => (syncDataToServer(context)),
              ),
            ),
            // const SizedBox(height: 8),
            // Card(
            //   color: Colors.red[50],
            //   child: ListTile(
            //     leading:const Icon(Icons.delete_forever, color: Colors.white),
            //     title: const Text('Clear data', style: TextStyle(color: Colors.white)),
            //     onTap: () => _confirmClearData(context),
            //   ),
            // ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(8.0),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'v1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
