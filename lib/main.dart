import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/webview_screen.dart';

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
      routes: {
        '/login': (context) => const LoginScreen(),
        '/webview': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
          return WebViewScreen(
            userEmail: args?['userEmail'] ?? 'user@example.com',
            userName: args?['userName'] ?? 'User',
            accessToken: args?['accessToken'],
          );
        },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}