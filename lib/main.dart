import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// IMPORTANT: Make sure these import paths match your actual folder structure!
import 'features/staticpage/providers/cart_provider.dart';
import 'features/staticpage/providers/app_state_provider.dart';
import 'features/staticpage/screens/home_screen.dart';

void main() {
  runApp(
    // ── THIS IS THE FIX: Wrap the app in the Providers! ──
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gargi Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5b6aff)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}