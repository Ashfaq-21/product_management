import 'package:flutter/material.dart';
import 'package:product_management/components/grid_button.dart';
import 'package:product_management/screens/barcode_print_page.dart';
import 'package:product_management/screens/order_list_page.dart';
import 'package:product_management/screens/history_page.dart';
import 'package:product_management/screens/scan_assign_page.dart';
import 'package:product_management/screens/scan_checkout_page.dart';
import 'package:product_management/screens/settings/settings_page.dart';
import 'package:product_management/utils/colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  void navigateTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product Management',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.fromLTRB(0, 0, 8, 0),
        //     child: IconButton(
        //       icon: const Icon(Icons.settings),
        //       onPressed: () => navigateTo(context, SettingsPage()),
        //     ),
        //   ),
        // ],
        centerTitle: true,
        toolbarHeight: 75,
        elevation: 5,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            // gradient: LinearGradient(
            //   colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
            color: colorPrimary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              HomeGridButton(
                icon: Icons.print,
                label: 'Print Barcodes',
                onTap: () => navigateTo(context, const BarcodePrintPage()),
              ),
              HomeGridButton(
                icon: Icons.assignment_turned_in,
                label: 'Scan and Assign',
                onTap: () => navigateTo(context, const ScanAssignPage()),
              ),
              HomeGridButton(
                icon: Icons.logout,
                label: 'Scan and Checkout',
                onTap: () => navigateTo(context, ScanCheckoutPage()),
              ),
              HomeGridButton(
                icon: Icons.filter_list,
                label: 'Order List',
                onTap: () => navigateTo(context, const FilteredListPage()),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => navigateTo(context,  SettingsPage()),
        backgroundColor: colorPrimary,
        child: const Icon(Icons.settings, color: Colors.white,),
      ),
      // bottomNavigationBar: BottomAppBar(
      //   color: colorPrimary,
      //   child: Row(
      //     mainAxisAlignment: MainAxisAlignment.spaceAround,
      //     children: [
      //       IconButton(
      //         icon: const Icon(Icons.home),
      //         color: Colors.white,
      //         onPressed: () => Navigator.push(
      //             context, MaterialPageRoute(builder: (_) => const HomePage())),
      //       ),
      //       IconButton(
      //         onPressed: () => Navigator.push(
      //             context, MaterialPageRoute(builder: (_) => HistoryPage())),
      //         icon: const Icon(Icons.history),
      //         color: Colors.white,
      //       ),
      //       IconButton(
      //         icon: const Icon(Icons.settings),
      //         onPressed: () => Navigator.push(
      //             context, MaterialPageRoute(builder: (_) => SettingsPage())),
      //         color: Colors.white,
      //       ),
      //     ],
      //   ),
      // ),
    );
  }
}
