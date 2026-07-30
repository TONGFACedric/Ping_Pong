// lib/widgets/game_over_dialog.dart
//
// The dialog shown when a solo game ends, offering to restart or return
// to the main menu.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';

/// Shows the "game over" dialog, unless the game is no longer over or the
/// screen is no longer visible.
void showGameOverDialog(BuildContext context) {
  final gameManager = context.read<GameManager>();
  final state = gameManager.state;

  if (state.status != GameStatus.gameOver) return;
  if (ModalRoute.of(context)?.isCurrent != true) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text("PARTIE TERMINÉE!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Score Joueur: ${state.playerScore}",
              style: const TextStyle(color: AppColors.player),
            ),
            Text(
              "Score Adversaire: ${state.opponentScore}",
              style: const TextStyle(color: AppColors.opponent),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text("Que voulez-vous faire ensuite ?"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              gameManager.startSoloGame();
            },
            child: const Text(
              "RECOMMENCER",
              style: TextStyle(color: AppColors.player),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              gameManager.resetGame();
            },
            child: const Text(
              "MENU PRINCIPAL",
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      );
    },
  );
}
