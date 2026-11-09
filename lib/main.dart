import 'package:flutter/material.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart'; // 1. Impor search_screen.dart
import 'screens/sign_in_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wisata Candi',
      debugShowCheckedModeBanner: false,

      // Pengaturan tema aplikasi
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(
            color: Colors.deepPurple,
          ),
          titleTextStyle: TextStyle(
            color: Colors.deepPurple,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ).copyWith(
          primary: Colors.deepPurple,
          surface: Colors.deepPurple.shade50,
        ),

        useMaterial3: true,
      ),

      // Halaman awal aplikasi diubah ke SearchScreen
      home: const SearchScreen(),
    );
  }
}