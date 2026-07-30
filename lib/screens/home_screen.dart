// lib/screens/home_screen.dart
//
// The single screen of the app. It just arranges the pieces (field, HUD,
// menu, buttons) in a Stack and wires the menu's callbacks to the
// GameManager — all the actual UI is built by the small widgets in
// lib/widgets/.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/models/game_mode.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';
import 'package:ping_pong/screens/curtain_screen.dart';
import 'package:ping_pong/widgets/connection_badge.dart';
import 'package:ping_pong/widgets/game_field.dart';
import 'package:ping_pong/widgets/game_hud.dart';
import 'package:ping_pong/widgets/game_over_dialog.dart';
import 'package:ping_pong/widgets/settings_button.dart';
import 'package:ping_pong/widgets/touch_control_area.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameManager>().state;
    final bool gameHasStarted = state.status != GameStatus.waiting;

    // A game that just ended pops up the "game over" dialog once.
    if (state.status == GameStatus.gameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGameOverDialog(context);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            if (gameHasStarted) ...[
              const GameField(),
              const TouchControlArea(),
              const GameHud(),
            ],
            IgnorePointer(
              // The menu stays in the tree (faded out) so its exit
              // animation can play, but shouldn't intercept touches once
              // the game is running.
              ignoring: gameHasStarted,
              child: _CurtainMenu(gameHasStarted: gameHasStarted),
            ),
            const ConnectionBadge(),
            const SettingsButton(),
          ],
        ),
      ),
    );
  }
}

/// Wires the [CurtainScreen] menu to the [GameManager].
class _CurtainMenu extends StatelessWidget {
  final bool gameHasStarted;

  const _CurtainMenu({required this.gameHasStarted});

  @override
  Widget build(BuildContext context) {
    final gameManager = context.read<GameManager>();
    final state = context.watch<GameManager>().state;

    return CurtainScreen(
      gameHasStarted: gameHasStarted,
      score: state.playerScore,
      currentGameMode: gameManager.currentGameMode,
      isSearchingOpponent: state.isSearchingOpponent,
      onGameModeSelected: (mode) {
        if (mode == GameMode.SOLO) {
          gameManager.startSoloGame();
        } else if (mode == GameMode.MULTIJOUEUR) {
          gameManager.joinMultiplayer();
        }
      },
    );
  }
}
