// lib/widgets/connection_badge.dart
//
// Small text badge in the top-left corner showing the online connection
// status. Hidden entirely outside of online matches.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';

class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameManager>().state;

    // Only relevant for online matches (or while the connection is being tested).
    if (!state.isOnlineMatch && state.status != GameStatus.playing) {
      return const SizedBox.shrink();
    }

    final _StatusVisual visual = _visualFor(state.connectionStatus);

    return Positioned(
      top: AppSpacing.xs,
      left: AppSpacing.sm,
      child: Text(
        visual.label,
        style: TextStyle(
          color: visual.color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  _StatusVisual _visualFor(String status) {
    switch (status) {
      case 'connected':
        return const _StatusVisual('EN LIGNE', AppColors.accent);
      case 'connecting':
        return const _StatusVisual('CONNEXION...', AppColors.opponent);
      case 'error':
        return const _StatusVisual('ERREUR', AppColors.error);
      default:
        return _StatusVisual(
          'DECONNECTÉ',
          AppColors.text.withValues(alpha: 0.5),
        );
    }
  }
}

class _StatusVisual {
  final String label;
  final Color color;

  const _StatusVisual(this.label, this.color);
}
