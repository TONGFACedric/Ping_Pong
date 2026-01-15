// curtain_screen.dart

// Importe les outils de base pour la construction d'interfaces utilisateur Flutter.
import 'package:flutter/material.dart';
// Importe les définitions de mode de jeu et de difficulté.
import 'package:ping_pong/game_mode_refactored.dart';

// Constantes pour le style (répliquées pour l'autonomie)
const Color kModalColor = Color(0xFF18202A);
const Color kAccentColor = Color(0xFF00A3A3);
const Color kPlayerColor = Color(0xFFFF33CC);
const Color kOpponentColor = Color(0xFFCCFF33);
const Color kTextColor = Color(0xFFE0E0E0);
const Color kErrorColor = Color(0xFFE53935);
const BoxShadow kDarkmorphismInnerShadow = BoxShadow(
  color: Color(0xFF080A0C),
  offset: Offset(2, 2),
  blurRadius: 4,
  spreadRadius: 0,
);

// Styles de texte (Modern-Retro Digital)
const TextStyle kTitleStyle = TextStyle(
  color: kPlayerColor,
  fontSize: 36,
  fontWeight: FontWeight.w900,
  letterSpacing: 4.0, // Style rétro-moderne
);
const TextStyle kLabelStyle = TextStyle(
  color: kAccentColor,
  fontSize: 16,
  letterSpacing: 1.2,
);
const TextStyle kInfoStyle = TextStyle(color: kTextColor, fontSize: 16);
// FIN Constantes

// Widget sans état pour l'écran de menu.
class CurtainScreen extends StatelessWidget {
  // ... (propriétés inchangées)
  final bool gameHasStarted;
  final int score;
  final int level;
  final GameMode currentGameMode;
  final Difficulty currentDifficulty;
  final bool isSearchingOpponent;
  final Function(GameMode)? onGameModeSelected;
  final Function(Difficulty)? onDifficultySelected;

  // Constructeur avec paramètres requis et optionnels.
  const CurtainScreen({
    super.key,
    required this.gameHasStarted,
    required this.currentGameMode,
    required this.currentDifficulty,
    this.score = 0,
    this.level = 1,
    this.isSearchingOpponent = false,
    this.onGameModeSelected,
    this.onDifficultySelected,
  });

  // Crée un bouton avec le style Darkmorphism discret
  Widget _buildDarkmorphismButton({
    required String text,
    required bool isSelected,
    required VoidCallback onPressed,
    Color activeColor = kAccentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        // Darkmorphism appliqué sur le container pour les ombres
        boxShadow: isSelected
            ? [
                // Forte lueur pour le bouton actif (addictif)
                BoxShadow(
                  color: activeColor.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : [
                // Ombre sombre pour l'effet enfoncé (Darkmorphism discret)
                kDarkmorphismInnerShadow,
              ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          // Utilise la couleur du modal si non sélectionné, ou la couleur active (néon) si sélectionné.
          backgroundColor: isSelected ? activeColor : kModalColor,
          foregroundColor: isSelected ? kModalColor : kTextColor,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          elevation: 0, // Annule l'élévation par défaut de Flutter
        ),
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // `AnimatedOpacity` permet d'animer l'opacité (l'estompement) du widget.
    return AnimatedOpacity(
      // Opacité: 0.0 si le jeu est lancé, 1.0 sinon.
      opacity: gameHasStarted ? 0.0 : 1.0,
      duration: const Duration(
        milliseconds: 600,
      ), // Transition plus lente (relaxant)
      child: Container(
        // Fond sombre subtil
        color: kModalColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Affiche le titre du jeu.
              const Text("PING PONG", style: kTitleStyle),
              const SizedBox(height: 30),
              // Label pour la sélection du mode.
              const Text("CHOISISSEZ VOTRE MODE", style: kLabelStyle),
              const SizedBox(height: 15),
              // Rangée pour les boutons SOLO et MULTIJOUEUR.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Bouton SOLO (Néon Magenta).
                  _buildDarkmorphismButton(
                    text: 'SOLO',
                    isSelected: currentGameMode == GameMode.SOLO,
                    onPressed: () => onGameModeSelected?.call(GameMode.SOLO),
                    activeColor: kPlayerColor,
                  ),
                  const SizedBox(width: 20),
                  // Bouton MULTIJOUEUR (Néon Citron Vert).
                  _buildDarkmorphismButton(
                    text: 'MULTIJOUEUR',
                    isSelected: currentGameMode == GameMode.MULTIJOUEUR,
                    onPressed: () =>
                        onGameModeSelected?.call(GameMode.MULTIJOUEUR),
                    activeColor: kOpponentColor,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Affiche la sélection de difficulté uniquement en mode SOLO.
              if (currentGameMode == GameMode.SOLO)
                Column(
                  children: [
                    const Text("DIFFICULTÉ", style: kLabelStyle),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // Crée un bouton pour chaque niveau de l'énumération `Difficulty`.
                      children: Difficulty.values.map((difficulty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5.0),
                          child: _buildDarkmorphismButton(
                            text: _getDifficultyText(difficulty),
                            isSelected: currentDifficulty == difficulty,
                            onPressed: () =>
                                onDifficultySelected?.call(difficulty),
                            activeColor: _getDifficultyColor(difficulty),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),

              // Affiche un indicateur de chargement en mode MULTIJOUEUR si la recherche est active.
              if (currentGameMode == GameMode.MULTIJOUEUR)
                const SizedBox(height: 40),

              if (isSearchingOpponent)
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(color: kAccentColor),
                      const SizedBox(height: 15),
                      Text(
                        "Recherche d'adversaire...",
                        style: kLabelStyle.copyWith(color: kAccentColor),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 50),

              // Affiche les informations de score seulement si un score précédent existe.
              if (score > 0) ...[
                Text(
                  "DERNIÈRE PARTIE :",
                  style: kLabelStyle.copyWith(
                    color: kTextColor.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Score: $score",
                  style: kInfoStyle.copyWith(
                    color: kPlayerColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Niveau: $level",
                  style: kInfoStyle.copyWith(color: kOpponentColor),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Retourne une couleur spécifique pour chaque niveau de difficulté (mise à jour pour la nouvelle charte).
  Color _getDifficultyColor(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.FACILE:
        return kAccentColor; // Teal Cyan
      case Difficulty.MOYEN:
        return kOpponentColor; // Néon Citron Vert
      case Difficulty.DIFFICILE:
        return kErrorColor; // Rouge
    }
  }

  // Retourne le texte en majuscules pour chaque niveau de difficulté.
  String _getDifficultyText(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.FACILE:
        return 'FACILE';
      case Difficulty.MOYEN:
        return 'MOYEN';
      case Difficulty.DIFFICILE:
        return 'DIFFICILE';
    }
  }
}
