import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'second_screen_with_data.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/detail': (context) =>
            const SecondScreenWithData(), // Halaman Detail
      },
    );
  }
}