// App-Einstieg des RPG World Designers.

import 'package:flutter/material.dart';

import 'screens/generator_screen.dart';

void main() {
  runApp(const RpgWorldDesignerApp());
}

/// Wurzel-Widget der Anwendung.
class RpgWorldDesignerApp extends StatelessWidget {
  const RpgWorldDesignerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RPG World Designer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const GeneratorScreen(),
    );
  }
}