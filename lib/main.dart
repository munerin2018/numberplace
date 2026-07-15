// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、ゲーム画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/game_screen.dart';

void main() {
  runApp(const NumberPlaceApp());
}

class NumberPlaceApp extends StatelessWidget {
  const NumberPlaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ナンプレ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const GameScreen(),
    );
  }
}
