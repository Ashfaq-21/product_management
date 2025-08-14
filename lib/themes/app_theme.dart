import 'package:flutter/material.dart';
import 'package:product_management/utils/colors.dart';

class AppTheme {
  static final darkTheme = ThemeData(
    primaryColor: colorPrimary,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor:  Colors.blue,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      textColor: Colors.white,
      tileColor: Colors.blue,
    ),
    dividerColor: const Color.fromARGB(255, 17, 160, 232),
    cardColor: Colors.white,
    
  );
}