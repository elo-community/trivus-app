import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const TrivusApp());
}

class TrivusApp extends StatelessWidget {
  const TrivusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trivus App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}