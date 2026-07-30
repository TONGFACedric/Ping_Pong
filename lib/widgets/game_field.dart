// lib/widgets/game_field.dart
//
// The playing field: center line, border, both paddles, and the ball.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/models/game_mode.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';
import 'package:ping_pong/widgets/game_ball.dart';
import 'package:ping_pong/widgets/game_paddle.dart';

class GameField extends StatelessWidget {
  const GameField({super.key});

  @override
  Widget build(BuildContext context) {
    final gameManager = context.watch<GameManager>();
    final state = gameManager.state;
    final GameMode effectiveMode = state.isOnlineMatch
        ? GameMode.MULTIJOUEUR
        : GameMode.SOLO;

    return Stack(
      children: [
        // Discreet center line.
        Center(
          child: Container(
            height: 2,
            width: double.infinity,
            color: AppColors.accent.withValues(alpha: 0.3),
          ),
        ),

        // Field border.
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.5),
              width: 2.0,
            ),
          ),
        ),

        // Score watermarks, one per half of the field. Drawn behind the
        // paddles and ball so they never get in the way of gameplay.
        _ScoreWatermark(
          score: state.opponentScore,
          color: AppColors.opponent,
          alignment: const Alignment(0, -0.45),
        ),
        _ScoreWatermark(
          score: state.playerScore,
          color: AppColors.player,
          alignment: const Alignment(0, 0.45),
        ),

        // Opponent paddle (top).
        MyBar(
          x: state.opponentPaddleX,
          y: -0.9,
          barWidth: 0.4,
          thisIsOpponent: true,
          gameMode: effectiveMode,
          isOnlineMatch: state.isOnlineMatch,
        ),

        // Player paddle (bottom).
        MyBar(
          x: state.playerPaddleX,
          y: 0.9,
          barWidth: 0.4,
          thisIsOpponent: false,
          gameMode: effectiveMode,
          isOnlineMatch: state.isOnlineMatch,
        ),

        MyBall(
          x: state.ballX,
          y: state.ballY,
          isMoving: state.status == GameStatus.playing,
          isPlayer2: gameManager.isPlayer2,
        ),
      ],
    );
  }
}

/// A large, translucent score number shown as a watermark in one half of
/// the field, so each player sees their own score without a separate HUD.
class _ScoreWatermark extends StatelessWidget {
  final int score;
  final Color color;
  final Alignment alignment;

  const _ScoreWatermark({
    required this.score,
    required this.color,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Text(
        '$score',
        style: TextStyle(
          color: color.withValues(alpha: 0.18),
          fontSize: 120,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}
