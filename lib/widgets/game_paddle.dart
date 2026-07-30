// lib/widgets/game_paddle.dart

// Importe les outils de base pour la construction d'interfaces utilisateur Flutter.
import 'package:flutter/material.dart';
// Importe les définitions de mode de jeu pour la logique de couleur.
import 'package:ping_pong/models/game_mode.dart';
import 'package:ping_pong/theme/app_theme.dart';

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
  Color get _barColor => thisIsOpponent ? AppColors.opponent : AppColors.player;

  @override
  Widget build(BuildContext context) {
    final barColor = _barColor;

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
            AppColors.innerShadow,
            // Lueur subtile néon, plus forte sur les raquettes pour la visibilité.
            ...AppColors.glow(barColor, strength: 0.7),
          ],
        ),
      ),
    );
  }
}
