// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/screens/home_screen.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GameManager(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Ping Pong',
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
