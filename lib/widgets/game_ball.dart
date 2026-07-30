// lib/widgets/game_ball.dart

// Importe les outils de base pour la construction d'interfaces utilisateur Flutter.
import 'package:flutter/material.dart';
import 'package:ping_pong/theme/app_theme.dart';

// Widget sans état représentant la balle.
class MyBall extends StatelessWidget {
  // Position horizontale normalisée (-1.0 à 1.0).
  final double x;
  // Position verticale normalisée (-1.0 à 1.0).
  final double y;
  // Détermine la couleur (néon si en mouvement, gris doux si immobile).
  final bool isMoving;
  // Indique si le client actuel est le joueur 2 (nécessaire pour inverser l'affichage).
  final bool isPlayer2;

  // Constructeur constant pour le widget.
  const MyBall({
    super.key,
    required this.x,
    required this.y,
    required this.isMoving,
    required this.isPlayer2,
  });

  @override
  Widget build(BuildContext context) {
    // Variables pour les coordonnées affichées (coordonnées d'entrée par défaut).
    double displayX = x;
    double displayY = y;

    // Logique de correction de la perspective pour le mode multijoueur :
    if (isPlayer2) {
      displayX = -x;
      displayY = -y;
    }

    // Détermine la couleur de base de la balle (Accent color) : néon si mouvement, gris doux sinon.
    final Color ballColor = isMoving
        ? AppColors.accent
        : AppColors.text.withValues(alpha: 0.3);

    // `Align` positionne la balle à l'intérieur de son parent en utilisant les coordonnées normalisées.
    return Align(
      alignment: Alignment(displayX, displayY),
      // Conteneur pour dessiner la forme physique de la balle.
      child: Container(
        width: 20, // Taille fixe.
        height: 20,
        decoration: BoxDecoration(
          color: ballColor,
          shape: BoxShape.circle, // Définit la forme circulaire.
          boxShadow: [
            // Darkmorphism : Ombre sombre pour l'effet enfoncé
            AppColors.innerShadow,
            // Lueur subtile néon (feedback visuel satisfaisant)
            ...AppColors.glow(ballColor, strength: 0.6),
          ],
        ),
      ),
    );
  }
}
