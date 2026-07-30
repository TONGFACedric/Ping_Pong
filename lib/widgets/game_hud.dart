// lib/widgets/game_hud.dart
//
// Top-of-screen HUD shown once a game is running. Scores now live as
// watermarks in each half of the field (see GameField), so this only shows
// the player's role (J1/J2) during an online match.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key});

  @override
  Widget build(BuildContext context) {
    final gameManager = context.watch<GameManager>();
    final state = gameManager.state;

    // Nothing to show outside of online matches.
    if (!state.isOnlineMatch) return const SizedBox.shrink();

    // Fades into the background while actively playing so it doesn't distract.
    final double opacity = state.status == GameStatus.playing ? 0.3 : 1.0;

    // `Positioned` must be a direct child of `Stack`, so it has to be the
    // outermost widget here — `Opacity` goes inside it, not the other way
    // around.
    return Positioned(
      top: AppSpacing.md + 4,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: opacity,
        child: Center(child: _ModeColumn(gameManager: gameManager)),
      ),
    );
  }
}

class _ModeColumn extends StatelessWidget {
  final GameManager gameManager;

  const _ModeColumn({required this.gameManager});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('MODE', style: AppTextStyles.hudLabel),
        Text(
          gameManager.getPlayerRoleText(),
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
