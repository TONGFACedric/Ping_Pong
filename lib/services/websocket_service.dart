// Importe pour l'encodage/décodage JSON.
import 'dart:convert';
// Importe pour les opérations asynchrones.
import 'dart:async';
// Importe la bibliothèque pour la gestion du canal WebSocket.
import 'package:web_socket_channel/web_socket_channel.dart';

// Classe singleton pour gérer la connexion WebSocket unique.
class WebSocketService {
  // Crée l'instance interne unique (modèle Singleton).
  static final WebSocketService _instance = WebSocketService._internal();
  // Factory pour garantir le retour de l'instance unique.
  factory WebSocketService() => _instance;
  // Constructeur privé.
  WebSocketService._internal();

  // Le canal de communication actif. Nullable car il peut ne pas être connecté.
  WebSocketChannel? _channel;
  // URL par défaut du serveur.
  String _serverUrl = 'ws://localhost:8080/ws';
  // État de la connexion.
  bool _isConnected = false;

  // Déclaration des fonctions de callback (gestionnaires d'événements) pour les messages reçus.
  Function(String)? onOpponentMove;
  Function(String)? onGameStart;
  Function(String)? onOpponentDisconnected;
  Function(String)? onConnectionStatusChanged;
  Function(String)? onBallState;
  Function(String)? onScoreUpdate;

  // Définit l'URL du serveur en s'assurant qu'elle est correctement formatée (ws:// et /ws).
  void setServerUrl(String url) {
    if (!url.startsWith('ws://') && !url.startsWith('wss://')) {
      url = 'ws://$url';
    }
    if (!url.endsWith('/ws')) {
      url = '$url/ws';
    }
    _serverUrl = url;
  }

  // Récupère l'URL du serveur.
  String getServerUrl() => _serverUrl;

  // Tente d'établir une connexion asynchrone au serveur.
  Future<bool> connect({int timeoutSeconds = 10}) async {
    try {
      onConnectionStatusChanged?.call('connecting');
      // Crée le canal WebSocket à partir de l'URI.
      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      _isConnected = true;

      // Commence à écouter le flux de messages entrants.
      _channel!.stream.listen(
        _handleMessage, // Gère un message reçu.
        onError: _handleError, // Gère une erreur de connexion.
        onDone: _handleDisconnection, // Gère la fermeture de la connexion.
      );

      // Petite pause pour s'assurer que le canal a le temps de s'ouvrir.
      await Future.delayed(const Duration(milliseconds: 500));

      onConnectionStatusChanged?.call('connected');
      return true;
    } catch (e) {
      _isConnected = false;
      onConnectionStatusChanged?.call('error');
      return false; // Échec de connexion.
    }
  }

  // Envoie la position de la balle (non utilisé par le client, mais défini pour la complétude).
  void sendBallPosition(double ballX, double ballY, String playerId) {
    if (!_isConnected) return;
    final msg = json.encode({
      'type': 'ball_move',
      'payload': {
        'playerId': playerId,
        'ballX': ballX,
        'ballY': ballY,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    });
    _channel?.sink.add(msg); // Ajoute le message à l'émetteur du canal.
  }

  // Distribue les messages JSON reçus aux fonctions de callback appropriées.
  void _handleMessage(dynamic message) {
    try {
      final data = json.decode(message);
      final type = data['type'];
      final payload = data['payload'];

      // Utilise le champ 'type' pour déterminer l'action à exécuter.
      switch (type) {
        case 'opponent_move':
          onOpponentMove?.call(json.encode(payload));
          break;
        case 'game_start':
          onGameStart?.call(json.encode(payload));
          break;
        case 'opponent_disconnected':
          onOpponentDisconnected?.call(json.encode(payload));
          break;
        case 'ball_state':
          onBallState?.call(json.encode(payload));
          break;
        case 'score_update':
          onScoreUpdate?.call(json.encode(payload));
          break;
        default:
          print('⚠️ Type de message inconnu: $type');
      }
    } catch (e) {
      print('❌ Erreur parsing message: $e');
    }
  }

  // Envoie la position X de la raquette du joueur au serveur.
  void sendPlayerPosition(double playerX, String playerId) {
    if (!_isConnected) return;

    final msg = json.encode({
      'type': 'player_move',
      'payload': {
        'playerId': playerId,
        'positionX': playerX, // Position normalisée.
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    });
    _channel?.sink.add(msg);
  }

  // Envoie une requête au serveur pour joindre la file de matchmaking.
  void joinMatchmaking() {
    if (!_isConnected) return;

    final msg = json.encode({
      'type': 'join_matchmaking',
      'payload': {
        'playerId': 'player_${DateTime.now().millisecondsSinceEpoch}',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    });
    _channel?.sink.add(msg);
  }

  // Gère l'erreur de connexion.
  void _handleError(error) {
    _isConnected = false;
    onConnectionStatusChanged?.call('error');
  }

  // Gère la fermeture de la connexion par le serveur ou le client.
  void _handleDisconnection() {
    _isConnected = false;
    onConnectionStatusChanged?.call('disconnected');
  }

  // Ferme explicitement la connexion côté client.
  void disconnect() {
    _channel?.sink.close();
    _isConnected = false;
    onConnectionStatusChanged?.call('disconnected');
  }
}
