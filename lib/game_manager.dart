// Énumérations de jeu.
import 'game_mode_refactored.dart';
// Importe le support JSON.
import 'dart:convert' show json;
// Importe pour le Timer.
import 'dart:async';
// Importe les outils Flutter.
import 'package:flutter/material.dart';
// Service client WebSocket.
import 'websocket_service_refactored.dart';

// Énumération pour l'état du jeu (pour le menu, pause, etc.).
enum GameStatus { waiting, playing, paused, gameOver }

// Classe immuable (GameState) pour contenir toutes les données du jeu.
class GameState {
  final double ballX;
  final double ballY;
  final double playerPaddleX;
  final double opponentPaddleX;
  final int playerScore;
  final int opponentScore;
  final GameStatus status;
  final bool isOnlineMatch;
  final String connectionStatus;
  final bool isSearchingOpponent;

  // Constructeur constant pour `GameState`.
  const GameState({
    required this.ballX,
    required this.ballY,
    required this.playerPaddleX,
    required this.opponentPaddleX,
    required this.playerScore,
    required this.opponentScore,
    required this.status,
    required this.isOnlineMatch,
    required this.connectionStatus,
    required this.isSearchingOpponent,
  });

  // Méthode utilitaire pour créer une nouvelle instance avec des valeurs mises à jour (maintient l'immutabilité).
  GameState copyWith({
    double? ballX,
    double? ballY,
    double? playerPaddleX,
    double? opponentPaddleX,
    int? playerScore,
    int? opponentScore,
    GameStatus? status,
    bool? isOnlineMatch,
    String? connectionStatus,
    bool? isSearchingOpponent,
  }) {
    return GameState(
      // Si le paramètre est null, utilise la valeur actuelle.
      ballX: ballX ?? this.ballX,
      ballY: ballY ?? this.ballY,
      playerPaddleX: playerPaddleX ?? this.playerPaddleX,
      opponentPaddleX: opponentPaddleX ?? this.opponentPaddleX,
      playerScore: playerScore ?? this.playerScore,
      opponentScore: opponentScore ?? this.opponentScore,
      status: status ?? this.status,
      isOnlineMatch: isOnlineMatch ?? this.isOnlineMatch,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      isSearchingOpponent: isSearchingOpponent ?? this.isSearchingOpponent,
    );
  }
}

// Classe de gestion du jeu, qui hérite de `ChangeNotifier` pour la gestion d'état Flutter.
class GameManager extends ChangeNotifier {
  // Rôle du joueur ('player1' ou 'player2') en multijoueur.
  String? _playerNumber;
  // Getters simples pour le rôle du joueur.
  bool get isPlayer1 => _playerNumber == 'player1';
  bool get isPlayer2 => _playerNumber == 'player2';

  // Propriétés pour gérer le mode de jeu et la difficulté
  GameMode _currentGameMode = GameMode.SOLO;
  Difficulty _currentDifficulty = Difficulty.FACILE;

  // Getters pour exposer ces propriétés à l'UI
  GameMode get currentGameMode => _currentGameMode;
  Difficulty get currentDifficulty => _currentDifficulty;

  // État actuel du jeu, initialisé au mode d'attente.
  GameState _state = GameState(
    ballX: 0,
    ballY: 0,
    playerPaddleX: 0,
    opponentPaddleX: 0,
    playerScore: 0,
    opponentScore: 0,
    status: GameStatus.waiting,
    isOnlineMatch: false,
    connectionStatus: 'disconnected',
    isSearchingOpponent: false,
  );

  final WebSocketService _webSocketService =
      WebSocketService(); // Instance du service de communication.
  Timer? _gameTimer; // Timer pour la boucle de jeu solo.
  final double _ballSpeed = 0.01; // Vitesse de base de la balle (solo).
  Direction _ballXDirection =
      Direction.RIGHT; // Direction X de la balle (solo).
  Direction _ballYDirection = Direction.DOWN; // Direction Y de la balle (solo).
  String? _playerId; // ID unique du client.
  bool _disposed = false; // Indicateur pour le nettoyage.

  // Getter public pour l'état.
  GameState get state => _state;

  // Initialisation du gestionnaire.
  GameManager() {
    _setupWebSocketListeners(); // Configure les gestionnaires d'événements réseau.
    _configureDefaultServerUrl(); // Définit l'URL par défaut.
    _generatePlayerId(); // Crée un identifiant unique.
  }

  // Génère l'ID du joueur.
  void _generatePlayerId() {
    _playerId = 'player_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Définit l'URL par défaut du serveur (à remplacer par la bonne IP/URL).
  void _configureDefaultServerUrl() {
    _webSocketService.setServerUrl('ws://192.168.1.100:8080/ws');
  }

  // Configure les callbacks pour traiter les messages reçus du serveur.
  void _setupWebSocketListeners() {
    // Mouvement de la raquette adverse (en ligne).
    _webSocketService.onOpponentMove = (payload) {
      try {
        final data = json.decode(payload);
        // Récupère la position X absolue de l'adversaire.
        double absoluteOpponentX =
            data['positionX']?.toDouble() ?? _state.opponentPaddleX;

        // Stockage direct de la position.
        double localOpponentX = absoluteOpponentX;

        _updateState(_state.copyWith(opponentPaddleX: localOpponentX));
        print(
          'Adversaire reçu: Position absolue X=$absoluteOpponentX -> Local X=$localOpponentX',
        );
      } catch (e) {
        print('Erreur parsing mouvement adversaire: $e');
      }
    };

    // Le match en ligne a trouvé un adversaire et commence.
    _webSocketService.onGameStart = (payload) {
      try {
        final data = json.decode(payload);
        // Détermine si le client est le joueur 1 ou 2.
        _playerNumber = data['playerNumber'] == 1 ? 'player1' : 'player2';

        _updateState(
          _state.copyWith(
            isOnlineMatch: true,
            isSearchingOpponent: false,
            status: GameStatus.playing,
            playerScore: 0,
            opponentScore: 0,
          ),
        );
        _startGameLoop(); // Démarre la boucle de jeu (pour l'affichage en ligne).
        print('🎮 Jeu démarré - Je suis $_playerNumber');
      } catch (e) {
        print('Erreur parsing début de jeu: $e');
      }
    };

    // État de la balle reçu du serveur (en ligne).
    _webSocketService.onBallState = (payload) {
      try {
        final data = json.decode(payload);
        // Récupère les coordonnées absolues.
        double absoluteBallX = data['ballX']?.toDouble() ?? _state.ballX;
        double absoluteBallY = data['ballY']?.toDouble() ?? _state.ballY;

        // Met à jour l'état de la balle.
        _updateState(
          _state.copyWith(ballX: absoluteBallX, ballY: absoluteBallY),
        );
        print(
          '📥 Balle reçue: Position absolue X=$absoluteBallX, Y=$absoluteBallY',
        );
      } catch (e) {
        print('Erreur parsing état balle: $e');
      }
    };

    // Mise à jour du score.
    _webSocketService.onScoreUpdate = (payload) {
      try {
        final data = json.decode(payload);
        // Adapte le score en fonction du rôle (P1 ou P2) pour que le `playerScore` soit toujours le score local.
        if (isPlayer1) {
          _updateState(
            _state.copyWith(
              playerScore: data['player1Score'] ?? _state.playerScore,
              opponentScore: data['player2Score'] ?? _state.opponentScore,
            ),
          );
        } else {
          _updateState(
            _state.copyWith(
              playerScore: data['player2Score'] ?? _state.playerScore,
              opponentScore: data['player1Score'] ?? _state.opponentScore,
            ),
          );
        }
      } catch (e) {
        print('❌ Erreur parsing score: $e');
      }
    };

    // Changement de l'état de la connexion (connecting, connected, etc.).
    _webSocketService.onConnectionStatusChanged = (status) {
      _updateState(_state.copyWith(connectionStatus: status));
    };

    // Déconnexion de l'adversaire (en ligne).
    _webSocketService.onOpponentDisconnected = (payload) {
      _updateState(
        _state.copyWith(
          isOnlineMatch: false,
          isSearchingOpponent: false,
          status: GameStatus.waiting, // Retour à l'écran d'attente.
        ),
      );
      _stopGameLoop();
      _playerNumber = null;
    };
  }

  // Fonction centrale de mise à jour de l'état.
  void _updateState(GameState newState) {
    if (_disposed) return;
    _state = newState;
    notifyListeners(); // Informe les widgets UI (via Provider) que l'état a changé.
  }

  // Démarre une nouvelle partie solo.
  void startSoloGame() {
    _playerNumber = 'player1';
    _currentGameMode = GameMode.SOLO; // Mettre à jour le mode
    _updateState(
      _state.copyWith(
        status: GameStatus.playing,
        isOnlineMatch: false,
        playerScore: 0,
        opponentScore: 0,
      ),
    );
    _resetBall();
    _startGameLoop();
  }

  // Tente de se connecter au serveur et de rejoindre le matchmaking.
  void joinMultiplayer() async {
    _currentGameMode = GameMode.MULTIJOUEUR; // Mettre à jour le mode
    _updateState(_state.copyWith(isSearchingOpponent: true));
    bool connected = await _webSocketService.connect();
    if (connected) {
      _webSocketService
          .joinMatchmaking(); // Demande au serveur de trouver un match.
    } else {
      _updateState(_state.copyWith(isSearchingOpponent: false));
    }
  }

  // NOUVEAU : Méthode pour définir la difficulté
  void setDifficulty(Difficulty newDifficulty) {
    _currentDifficulty = newDifficulty;
    // On notifie les écouteurs pour mettre à jour l'UI (ex: CurtainScreen)
    notifyListeners();
  }

  void resetGame() {
    _stopGameLoop();
    _webSocketService.disconnect();
    _playerNumber = null;

    _updateState(
      GameState(
        ballX: 0,
        ballY: 0,
        playerPaddleX: 0,
        opponentPaddleX: 0,
        playerScore: 0,
        opponentScore: 0,
        status: GameStatus.waiting,
        isOnlineMatch: false,
        connectionStatus: 'disconnected',
        isSearchingOpponent: false,
      ),
    );

    // Rétablir les valeurs de mode/difficulté par défaut après un reset
    _currentGameMode = GameMode.SOLO;
    _currentDifficulty = Difficulty.FACILE;

    _generatePlayerId();
  }

  // Gère le mouvement de la raquette du joueur (appelé par le Listener dans `HomePageRefactored`).
  void movePlayerPaddle(double newX) {
    const double barWidth = 0.4;
    // Calcule et applique la limite pour que la raquette reste visible.
    final double limit = 1.0 - (barWidth / 2);
    final double clampedX = newX.clamp(-limit, limit);

    _updateState(_state.copyWith(playerPaddleX: clampedX));

    // Si en match en ligne, envoie la nouvelle position au serveur.
    if (_state.isOnlineMatch && _playerId != null) {
      double positionToSend = clampedX;
      _webSocketService.sendPlayerPosition(positionToSend, _playerId!);
      print(
        'Envoyé: Position locale X=$positionToSend (Joueur ${isPlayer2 ? "2" : "1"})',
      );
    }
  }

  // Réinitialise le jeu à l'état initial (retour au menu principal).
  // void resetGame() {
  //   _stopGameLoop();
  //   _webSocketService.disconnect();
  //   _playerNumber = null;
  //   _updateState(
  //     // Réinitialisation de toutes les valeurs de `GameState`.
  //     GameState(
  //       ballX: 0,
  //       ballY: 0,
  //       playerPaddleX: 0,
  //       opponentPaddleX: 0,
  //       playerScore: 0,
  //       opponentScore: 0,
  //       status: GameStatus.waiting,
  //       isOnlineMatch: false,
  //       connectionStatus: 'disconnected',
  //       isSearchingOpponent: false,
  //     ),
  //   );
  //   _generatePlayerId();
  // }

  // Met le jeu en pause (solo uniquement).
  void pauseGame() {
    _updateState(_state.copyWith(status: GameStatus.paused));
    _stopGameLoop();
  }

  // Reprend le jeu (solo uniquement).
  void resumeGame() {
    if (_state.status == GameStatus.paused && !_state.isOnlineMatch) {
      _updateState(_state.copyWith(status: GameStatus.playing));
      _startGameLoop();
    }
  }

  // Démarre la boucle de jeu pour le mode solo.
  void _startGameLoop() {
    _gameTimer?.cancel();
    // Crée un timer qui se déclenche environ 60 fois par seconde.
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_state.status == GameStatus.playing && !_state.isOnlineMatch) {
        _updateBallPosition(); // Calcule la nouvelle position de la balle.
        _checkSoloCollisions(); // Vérifie les rebonds.
        _moveOpponentPaddle(); // Déplace l'IA.
        _checkGameOver(); // Vérifie si un point a été marqué.
      }
    });
  }

  // Arrête la boucle de jeu.
  void _stopGameLoop() {
    _gameTimer?.cancel();
    _gameTimer = null;
  }

  // Calcule le mouvement de la balle en mode solo.
  void _updateBallPosition() {
    double newX = _state.ballX;
    double newY = _state.ballY;

    // Mise à jour de X et Y en fonction de la direction et de la vitesse.
    if (_ballXDirection == Direction.RIGHT) {
      newX += _ballSpeed;
    } else {
      newX -= _ballSpeed;
    }

    if (_ballYDirection == Direction.DOWN) {
      newY += _ballSpeed;
    } else {
      newY -= _ballSpeed;
    }

    // Gestion du rebond sur les murs latéraux.
    if (newX.abs() >= 1.0) {
      _ballXDirection = _ballXDirection == Direction.RIGHT
          ? Direction.LEFT
          : Direction.RIGHT;
      newX = newX.clamp(-1.0, 1.0);
    }

    _updateState(_state.copyWith(ballX: newX, ballY: newY));
  }

  // Vérifie les collisions avec les raquettes en mode solo (logique client).
  void _checkSoloCollisions() {
    const double barWidth = 0.4;
    const double paddleHeight = 0.05;

    // Collision avec la raquette du joueur (en bas).
    if (_ballYDirection == Direction.DOWN &&
        _state.ballY >= 0.9 - paddleHeight &&
        _state.ballY < 0.9) {
      // Vérifie si la balle est sur la raquette.
      if (_state.ballX >= _state.playerPaddleX - barWidth / 2 &&
          _state.ballX <= _state.playerPaddleX + barWidth / 2) {
        _ballYDirection = Direction.UP; // Rebond.
        _state = _state.copyWith(playerScore: _state.playerScore + 1); // Point.
        _adjustBallDirectionAfterHit(_state.playerPaddleX);
      }
    }

    // Collision avec la raquette de l'IA (en haut).
    if (_ballYDirection == Direction.UP &&
        _state.ballY <= -0.9 + paddleHeight &&
        _state.ballY > -0.9) {
      // Vérifie si la balle est sur la raquette.
      if (_state.ballX >= _state.opponentPaddleX - barWidth / 2 &&
          _state.ballX <= _state.opponentPaddleX + barWidth / 2) {
        _ballYDirection = Direction.DOWN; // Rebond.
        _state = _state.copyWith(
          opponentScore: _state.opponentScore + 1,
        ); // Point IA.
        _adjustBallDirectionAfterHit(_state.opponentPaddleX);
      }
    }
  }

  // Modifie la direction X de la balle après un rebond (effet de spin).
  void _adjustBallDirectionAfterHit(double paddleX) {
    const double barWidth = 0.4;
    final double relativeHit = (_state.ballX - paddleX) / (barWidth / 2);

    if (relativeHit > 0.2) {
      _ballXDirection = Direction.RIGHT;
    } else if (relativeHit < -0.2) {
      _ballXDirection = Direction.LEFT;
    }
  }

  // Logique du mouvement de l'IA (IA simple qui suit la balle uniquement quand elle descend).
  void _moveOpponentPaddle() {
    // L'IA ne bouge pas si la balle s'éloigne (vers le bas).
    if (_ballYDirection == Direction.DOWN) return;

    final double targetX = _state.ballX;
    final double currentOpponentX = _state.opponentPaddleX;
    const double maxMove = 0.02; // Vitesse de déplacement de l'IA.

    double newOpponentX = currentOpponentX;

    // Déplace la raquette vers la cible, à une vitesse limitée.
    if (currentOpponentX < targetX - maxMove) {
      newOpponentX += maxMove;
    } else if (currentOpponentX > targetX + maxMove) {
      newOpponentX -= maxMove;
    } else {
      newOpponentX = targetX;
    }

    const double barWidth = 0.4;
    final double limit = 1 - (barWidth / 2);
    newOpponentX = newOpponentX.clamp(
      -limit,
      limit,
    ); // Assure que l'IA reste dans les limites.

    _updateState(_state.copyWith(opponentPaddleX: newOpponentX));
  }

  // Vérifie si la balle est sortie de l'écran (point marqué).
  void _checkGameOver() {
    if (_state.ballY >= 1.0 || _state.ballY <= -1.0) {
      _updateState(_state.copyWith(status: GameStatus.gameOver));
      _stopGameLoop();
      _resetBall(); // Prépare la balle pour la nouvelle manche.
    }
  }

  // Réinitialise la balle au centre et lui donne une direction aléatoire.
  void _resetBall() {
    _updateState(_state.copyWith(ballX: 0, ballY: 0));
    _ballYDirection = Direction.DOWN; // Commence toujours vers le joueur.
    // Direction X aléatoire.
    _ballXDirection = [
      Direction.LEFT,
      Direction.RIGHT,
    ][DateTime.now().millisecond % 2];
  }

  // Méthodes pour configurer l'URL du serveur (utilisées dans les paramètres).
  void setServerUrl(String url) {
    _webSocketService.setServerUrl(url);
  }

  String getServerUrl() => _webSocketService.getServerUrl();

  Future<bool> testConnection() async {
    return await _webSocketService.connect();
  }

  // Méthodes utilitaires pour l'affichage du rôle/score dans l'UI.
  String getPlayerRoleText() {
    return isPlayer2 ? 'J2' : 'J1';
  }

  Color getPlayerRoleColor() {
    return isPlayer2 ? Colors.blue : Colors.green;
  }

  // Méthode de nettoyage appelée lors de la destruction du widget (essentiel pour les `ChangeNotifier`).
  @override
  void dispose() {
    _disposed = true;
    _stopGameLoop();
    _webSocketService.disconnect();
    super.dispose();
  }
}
