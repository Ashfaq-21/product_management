import 'package:flutter/material.dart';
import 'package:product_management/screens/home_page.dart';
import 'package:product_management/themes/app_theme.dart';

void main() {
  runApp(const ProductManagementApp());
}

class ProductManagementApp extends StatelessWidget {
  const ProductManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Management',
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}


