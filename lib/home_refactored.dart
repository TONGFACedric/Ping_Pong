// home_refactored.dart

// Importe les packages nécessaires.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/ball.dart';
import 'package:ping_pong/bar.dart';
import 'package:ping_pong/curtain_screen.dart';
import 'package:ping_pong/game_mode_refactored.dart';
import 'package:ping_pong/game_manager.dart';

// Constantes pour le style (répliquées pour l'autonomie)
const Color kBackgroundColor = Color(0xFF0D1117);
const Color kModalColor = Color(0xFF18202A);
const Color kAccentColor = Color(0xFF00A3A3);
const Color kPlayerColor = Color(0xFFFF33CC);
const Color kOpponentColor = Color(0xFFCCFF33);
const Color kTextColor = Color(0xFFE0E0E0);
const Color kErrorColor = Color(0xFFE53935);

// Styles de texte pour le HUD (addictif)
const TextStyle kHUDScoreStyle = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.bold,
  letterSpacing: 1.5, // Style digital/retro
);
const TextStyle kHUDLabelStyle = TextStyle(
  color: kTextColor,
  fontSize: 12,
  letterSpacing: 1.0,
);
// FIN Constantes

// Widget principal du jeu (StatelessWidget).
class HomePageRefactored extends StatelessWidget {
  const HomePageRefactored({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameManager>().state;
    // Le jeu est considéré comme "démarré" s'il n'est pas en statut 'waiting'.
    final bool gameHasStarted = state.status != GameStatus.waiting;

    // DÉCLENCHEMENT DU DIALOGUE APRÈS LA DÉFAITE
    if (state.status == GameStatus.gameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showGameOverDialog(context);
      });
    }

    return Scaffold(
      backgroundColor: kBackgroundColor, // Nouvelle couleur de fond
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Éléments du terrain de jeu
            if (gameHasStarted) ...[
              _buildGameField(context),
              _buildTouchControlArea(context),
              _buildGameHUD(context),
            ],

            // 2. ÉCRAN D'ACCUEIL / RIDEAU
            IgnorePointer(
              ignoring: gameHasStarted,
              child: _buildCurtainScreen(context),
            ),

            // 3. Boutons d'overlay
            _buildConnectionStatus(context),
            _buildSettingsButton(context),
          ],
        ),
      ),
    );
  }

  // Construit la zone invisible qui écoute les mouvements du doigt.
  Widget _buildTouchControlArea(BuildContext context) {
    return Positioned.fill(
      child: Listener(
        onPointerMove: (details) {
          final gameManager = context.read<GameManager>();
          final state = gameManager.state;

          if (state.status != GameStatus.playing) {
            return;
          }

          final screenWidth = MediaQuery.of(context).size.width;
          final dragDelta = details.delta.dx / (screenWidth / 1.5);
          final currentX = state.playerPaddleX;
          // Calcule la nouvelle position et la restreint aux limites.
          final newX = (currentX + dragDelta).clamp(-0.99, 0.99);

          // print('MOUVEMENT: $currentX -> $newX');
          gameManager.movePlayerPaddle(newX);
        },
        // Rend le Listener capable de détecter les mouvements sur toute sa surface.
        behavior: HitTestBehavior.translucent,
      ),
    );
  }

  // Construit et gère l'état de l'écran de menu.
  Widget _buildCurtainScreen(BuildContext context) {
    final gameManager = context.read<GameManager>();
    final state = context.watch<GameManager>().state;
    final bool gameHasStarted = state.status != GameStatus.waiting;

    return CurtainScreen(
      gameHasStarted: gameHasStarted,
      score: state.playerScore,
      level: 1,
      currentGameMode: gameManager.currentGameMode,
      currentDifficulty: gameManager.currentDifficulty,
      isSearchingOpponent: state.isSearchingOpponent,

      onGameModeSelected: (mode) {
        if (mode == GameMode.SOLO) {
          gameManager.startSoloGame();
        } else if (mode == GameMode.MULTIJOUEUR) {
          gameManager.joinMultiplayer();
        }
      },
      onDifficultySelected: gameManager.setDifficulty,
    );
  }

  // Construit les éléments interactifs du terrain (couleurs mises à jour).
  Widget _buildGameField(BuildContext context) {
    final gameManager = context.watch<GameManager>();
    final state = gameManager.state;

    return Stack(
      children: [
        // Ligne centrale du terrain de jeu (discrète)
        Center(
          child: Container(
            height: 2,
            width: double.infinity,
            color: kAccentColor.withOpacity(
              0.3,
            ), // Ligne d'accent subtile (relaxant)
          ),
        ),

        // Bordures du terrain de jeu (look néon sobre)
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: kAccentColor.withOpacity(0.5), // Couleur d'accent
              width: 2.0,
            ),
          ),
        ),

        // Raquette adversaire (en haut).
        MyBar(
          x: state.opponentPaddleX,
          y: -0.9,
          barWidth: 0.4,
          thisIsOpponent: true,
          gameMode: state.isOnlineMatch ? GameMode.MULTIJOUEUR : GameMode.SOLO,
          isOnlineMatch: state.isOnlineMatch,
        ),

        // Raquette joueur (en bas).
        MyBar(
          x: state.playerPaddleX,
          y: 0.9,
          barWidth: 0.4,
          onDragUpdate: null,
          thisIsOpponent: false,
          gameMode: state.isOnlineMatch ? GameMode.MULTIJOUEUR : GameMode.SOLO,
          isOnlineMatch: state.isOnlineMatch,
        ),

        // Balle.
        MyBall(
          x: state.ballX,
          y: state.ballY,
          isMoving: state.status == GameStatus.playing,
          isPlayer2: gameManager.isPlayer2,
        ),
      ],
    );
  }

  // Construit l'affichage des scores en haut de l'écran (HUD).
  Widget _buildGameHUD(BuildContext context) {
    final gameManager = context.watch<GameManager>();
    final state = gameManager.state;

    // Opacité pour le mode "jeu en cours" (relaxant)
    final double opacity = state.status == GameStatus.playing ? 0.3 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Positioned(
        top: 20,
        left: 0,
        right: 0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Score du joueur local (Néon Magenta).
            _buildScoreColumn('JOUEUR', state.playerScore, kPlayerColor),
            // Affichage du rôle J1/J2 ou du niveau (Accent Cyan).
            _buildModeColumn(state, gameManager),
            // Score de l'adversaire (Néon Citron Vert).
            _buildScoreColumn(
              state.isOnlineMatch ? 'ADVERSAIRE' : 'IA',
              state.opponentScore,
              kOpponentColor,
            ),
          ],
        ),
      ),
    );
  }

  // Gère et affiche le dialogue de fin de partie (stylisation mise à jour).
  void _showGameOverDialog(BuildContext context) {
    final gameManager = context.read<GameManager>();
    final state = gameManager.state;

    if (state.status != GameStatus.gameOver) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          // Le style du titre est hérité du `DialogTheme` dans `main.dart` (Néon Magenta)
          title: const Text("PARTIE TERMINÉE!"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Score Joueur: ${state.playerScore}",
                style: TextStyle(color: kPlayerColor),
              ),
              Text(
                "Score Adversaire: ${state.opponentScore}",
                style: TextStyle(color: kOpponentColor),
              ),
              const SizedBox(height: 15),
              const Text("Que voulez-vous faire ensuite ?"),
            ],
          ),
          actions: <Widget>[
            // Option 1: Recommencer (Néon Magenta)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                gameManager.startSoloGame();
              },
              child: Text("RECOMMENCER", style: TextStyle(color: kPlayerColor)),
            ),
            // Option 2: Menu Principal (Accent Cyan)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                gameManager.resetGame();
              },
              child: Text(
                "MENU PRINCIPAL",
                style: TextStyle(color: kAccentColor),
              ),
            ),
          ],
        );
      },
    );
  }

  // Sous-widget pour afficher une colonne de score (label et valeur).
  Widget _buildScoreColumn(String label, int score, Color color) {
    return Column(
      children: [
        Text(label, style: kHUDLabelStyle),
        Text(
          '$score',
          style: kHUDScoreStyle.copyWith(color: color), // Score néon (addictif)
        ),
      ],
    );
  }

  // Sous-widget pour afficher le rôle (J1/J2) ou le niveau (Solo).
  Widget _buildModeColumn(GameState state, GameManager gameManager) {
    return Column(
      children: [
        Text(state.isOnlineMatch ? 'MODE' : 'NIVEAU', style: kHUDLabelStyle),
        Text(
          state.isOnlineMatch ? gameManager.getPlayerRoleText() : '1',
          style: TextStyle(
            color: kAccentColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Construit l'indicateur d'état de connexion (Mise à jour du style/position).
  Widget _buildConnectionStatus(BuildContext context) {
    final state = context.watch<GameManager>().state;
    // Visible si match en ligne OU si le jeu n'a pas commencé pour voir le statut de base.
    if (!state.isOnlineMatch && state.status != GameStatus.playing) {
      return const SizedBox();
    }

    // Détermine la couleur en fonction du statut.
    Color color = kTextColor.withOpacity(0.5);
    String statusText = 'DECONNECTÉ';
    if (state.connectionStatus == 'connected') {
      color = kAccentColor;
      statusText = 'EN LIGNE';
    } else if (state.connectionStatus == 'connecting') {
      color = kOpponentColor;
      statusText = 'CONNEXION...';
    } else if (state.connectionStatus == 'error') {
      color = kErrorColor;
      statusText = 'ERREUR';
    }

    return Positioned(
      top: 5,
      left: 10,
      child: Text(
        statusText,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // Construit le bouton des paramètres/quitter (Mise à jour du style/position).
  Widget _buildSettingsButton(BuildContext context) {
    final gameManager = context.read<GameManager>();
    final state = gameManager.state;

    return Positioned(
      // NOUVELLE POSITION: En haut à droite
      top: 5,
      right: 5,
      child: Opacity(
        // Opacité réduite si l'écran de menu est actif.
        opacity: state.status == GameStatus.playing ? 1.0 : 0.5,
        child: Container(
          // Conteneur Darkmorphism
          decoration: BoxDecoration(
            color: kModalColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF080A0C),
                offset: Offset(1, 1),
                blurRadius: 3,
                spreadRadius: 0,
              ),
            ],
          ),
          child: _SettingsButton(gameManager: gameManager),
        ),
      ),
    );
  }
}

// Widget interne avec état pour gérer la logique de la boîte de dialogue de connexion.
class _SettingsButton extends StatefulWidget {
  final GameManager gameManager;

  const _SettingsButton({required this.gameManager});

  @override
  State<_SettingsButton> createState() => _SettingsButtonState();
}

class _SettingsButtonState extends State<_SettingsButton> {
  // Contrôleur pour l'entrée de texte de l'adresse IP.
  late final TextEditingController _ipController;
  // Indicateur si le test de connexion est en cours.
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    String currentUrl = widget.gameManager
        .getServerUrl()
        .replaceAll('ws://', '')
        .replaceAll('/ws', '');
    _ipController = TextEditingController(text: currentUrl);
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  // Affiche la boîte de dialogue des paramètres de connexion.
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        // `StatefulBuilder` permet de mettre à jour l'état (`_isTesting`) à l'intérieur du dialogue.
        return StatefulBuilder(
          builder: (context, setState) {
            return _buildSettingsDialogContent(setState);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Bouton engrenage ou croix (style mis à jour).
    return IconButton(
      onPressed: () {
        if (widget.gameManager.state.status == GameStatus.playing) {
          // Si en jeu, ouvre la confirmation pour quitter.
          _showResetGameDialog();
        } else {
          // Sinon, ouvre les paramètres.
          _showSettingsDialog();
        }
      },
      icon: Icon(
        // Icône 'X' si en jeu, 'Settings' sinon.
        widget.gameManager.state.status == GameStatus.playing
            ? Icons.close_rounded
            : Icons.settings,
        color: kAccentColor, // Couleur d'accent
        size: 20,
      ),
    );
  }

  // Affiche la boîte de dialogue de confirmation pour quitter la partie en cours. (Style mis à jour)
  void _showResetGameDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Quitter la partie ?',
            style: TextStyle(color: kPlayerColor),
          ),
          content: const Text('Votre score sera perdu.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'ANNULER',
                style: TextStyle(color: kAccentColor),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.gameManager.resetGame(); // Réinitialise le jeu.
              },
              child: Text(
                'QUITTER',
                style: TextStyle(color: kErrorColor),
              ), // Rouge pour l'action destructive
            ),
          ],
        );
      },
    );
  }

  // Construit le contenu de la boîte de dialogue des paramètres de connexion. (Style mis à jour)
  Widget _buildSettingsDialogContent(StateSetter setState) {
    return AlertDialog(
      title: const Text('Paramètres de Connexion'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ipController,
            style: const TextStyle(color: kTextColor),
            decoration: InputDecoration(
              labelText: 'Adresse IP du Serveur (ex: 192.168.1.100:8080)',
              hintText: 'La partie ws://.../ws sera ajoutée automatiquement.',
              labelStyle: TextStyle(color: kAccentColor),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: kAccentColor.withOpacity(0.5)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: kAccentColor),
              ),
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 10),
          // Affiche un indicateur de chargement si le test est en cours.
          if (_isTesting)
            Row(
              children: [
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kAccentColor,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Test de connexion en cours...'),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          // Désactivé pendant le test.
          onPressed: _isTesting ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'ANNULER',
            style: TextStyle(color: kErrorColor),
          ), // Rouge pour annuler
        ),
        TextButton(
          // Bouton pour lancer le test de connexion.
          onPressed: _isTesting ? null : _testConnection,
          child: Text(
            'TESTER',
            style: TextStyle(color: kOpponentColor),
          ), // Vert néon pour l'action principale
        ),
      ],
    );
  }

  // Tente de se connecter au serveur et affiche le résultat dans un SnackBar. (Style mis à jour)
  Future<void> _testConnection() async {
    // Met à jour l'état local pour afficher l'indicateur.
    setState(() => _isTesting = true);

    // Enregistre la nouvelle URL.
    widget.gameManager.setServerUrl(_ipController.text);
    // Lance la tentative de connexion via le `GameManager`.
    final bool connected = await widget.gameManager.testConnection();

    setState(() => _isTesting = false);

    if (!mounted) return;

    Navigator.of(context).pop(); // Ferme le dialogue.

    // Affiche la notification de résultat.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              connected ? Icons.check_circle : Icons.error,
              color: connected ? kOpponentColor : kErrorColor,
            ),
            const SizedBox(width: 8),
            Text(
              connected ? 'Connexion réussie!' : 'Échec de connexion',
              style: const TextStyle(color: kTextColor),
            ),
          ],
        ),
        backgroundColor:
            kModalColor, // Utilise la couleur sombre du modal pour la SnackBar
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
