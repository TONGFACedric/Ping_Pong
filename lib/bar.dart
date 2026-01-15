// bar.dart

// Importe les outils de base pour la construction d'interfaces utilisateur Flutter.
import 'package:flutter/material.dart';
// Importe les définitions de mode de jeu pour la logique de couleur.
import 'package:ping_pong/game_mode_refactored.dart';

// Constantes pour le style (répliquées pour l'autonomie)
const Color kPlayerColor = Color(0xFFFF33CC);
const Color kOpponentColor = Color(0xFFCCFF33);
const BoxShadow kDarkmorphismInnerShadow = BoxShadow(
  color: Color(0xFF080A0C),
  offset: Offset(2, 2),
  blurRadius: 4,
  spreadRadius: 0,
);
// FIN Constantes

// Widget sans état représentant la raquette (barre de jeu).
class MyBar extends StatelessWidget {
  // ... (propriétés inchangées)
  final double x;
  final double y;
  final double barWidth;
  final bool thisIsOpponent;
  final void Function(DragUpdateDetails)? onDragUpdate;
  final GameMode gameMode;
  final bool isOnlineMatch;

  // Constructeur constant.
  const MyBar({
    super.key,
    required this.x,
    required this.y,
    this.onDragUpdate,
    required this.barWidth,
    required this.thisIsOpponent,
    required this.gameMode,
    required this.isOnlineMatch,
  });

  // Détermine la couleur unique de la barre (Couleur néon pour l'addictivité).
  Color getBarColor() {
    if (thisIsOpponent) {
      return kOpponentColor; // Néon Citron Vert
    } else {
      return kPlayerColor; // Néon Magenta
    }
  }
  // Suppression de la méthode getBarColors (plus de dégradé pour la sobriété).

  @override
  Widget build(BuildContext context) {
    final barColor = getBarColor();

    // `Align` positionne la raquette en utilisant les coordonnées X et Y fournies.
    return Align(
      alignment: Alignment(x, y),
      child: Container(
        // Calcule la largeur réelle en pixels.
        width: MediaQuery.of(context).size.width * barWidth / 2,
        height: 20, // Hauteur fixe.
        decoration: BoxDecoration(
          color: barColor, // Couleur unie néon
          borderRadius: BorderRadius.circular(4), // Bords légèrement arrondis
          boxShadow: [
            // Darkmorphism : Ombre sombre pour l'effet enfoncé
            kDarkmorphismInnerShadow,
            // Lueur subtile néon
            BoxShadow(
              color: barColor.withOpacity(
                0.7,
              ), // Lueur plus forte sur les raquettes pour la visibilité
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
