// lib/widgets/touch_control_area.dart
//
// Invisible full-screen layer that turns horizontal finger drags into
// paddle movement while a game is being played.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/state/game_manager.dart';

class TouchControlArea extends StatelessWidget {
  const TouchControlArea({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Listener(
        onPointerMove: (details) => _handleDrag(context, details),
        // Makes the whole area (not just its edges) receive pointer events.
        behavior: HitTestBehavior.translucent,
      ),
    );
  }

  void _handleDrag(BuildContext context, PointerMoveEvent details) {
    final gameManager = context.read<GameManager>();
    final state = gameManager.state;

    if (state.status != GameStatus.playing) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final dragDelta = details.delta.dx / (screenWidth / 1.5);
    final newX = (state.playerPaddleX + dragDelta).clamp(-0.99, 0.99);

    gameManager.movePlayerPaddle(newX);
  }
}
