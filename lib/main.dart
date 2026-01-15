// main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/home_refactored.dart';
import 'package:ping_pong/game_manager.dart';

// Constantes pour la charte visuelle "Digital Noir et Néon Soothing"
// --------------------------------------------------------------------
const Color kBackgroundColor = Color(
  0xFF0D1117,
); // Noir Bleu Très Profond (Fond principal)
const Color kModalColor = Color(
  0xFF18202A,
); // Noir Bleu Subtil (Fonds de menus/dialogues)
const Color kAccentColor = Color(
  0xFF00A3A3,
); // Teal Cyan Mâtiné (Accent neutre, liserés, balle)
const Color kPlayerColor = Color(
  0xFFFF33CC,
); // Neon Magenta Doux (Joueur local, éléments actifs)
const Color kOpponentColor = Color(
  0xFFCCFF33,
); // Neon Citron Vert Doux (Adversaire, éléments d'opposition)
const Color kTextColor = Color(0xFFE0E0E0); // Gris Clair Doux
const Color kErrorColor = Color(0xFFE53935); // Rouge pour erreur/difficulté

// BoxShadows pour l'effet Neumorphism/Darkmorphism (discret)
const BoxShadow kDarkmorphismInnerShadow = BoxShadow(
  color: Color(0xFF080A0C), // Ombre plus sombre que le fond
  offset: Offset(2, 2),
  blurRadius: 4,
  spreadRadius: 0,
);
// --------------------------------------------------------------------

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
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: kBackgroundColor,
          primaryColor: kAccentColor,
          // Styles pour les boîtes de dialogue
          dialogTheme: DialogThemeData(
            backgroundColor: kModalColor, // Fond sombre subtil
            // Style de titre néon/digital
            titleTextStyle: const TextStyle(
              color: kPlayerColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
            contentTextStyle: const TextStyle(color: kTextColor, fontSize: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          // Styles pour les TextButton (utilisés dans les dialogues)
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: kAccentColor),
          ),
          // Styles pour les ElevatedButton (pour le fallback)
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: kModalColor,
              foregroundColor: kTextColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              shadowColor: Colors.transparent,
              elevation: 0,
            ),
          ),
        ),
        home: const HomePageRefactored(),
      ),
    );
  }
}
