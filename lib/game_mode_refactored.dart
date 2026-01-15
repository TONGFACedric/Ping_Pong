// Définit les modes de jeu possibles (solo contre l'IA ou multijoueur en ligne).
enum GameMode { SOLO, MULTIJOUEUR }

// Définit les niveaux de difficulté pour le mode solo (permet de moduler la vitesse de l'IA).
enum Difficulty { FACILE, MOYEN, DIFFICILE }

// Définit les directions cardinales de mouvement. Utilisé pour la physique de la balle en mode solo et la logique de l'IA.
enum Direction { UP, DOWN, RIGHT, LEFT }
