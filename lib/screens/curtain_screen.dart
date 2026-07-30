// lib/screens/curtain_screen.dart
//
// The menu ("curtain") screen shown before a game starts: lets the player
// pick a game mode, shows matchmaking status, and displays the previous
// game's score. It has no game logic of its own — everything it needs is
// passed in, and the chosen mode is reported back through the
// `onGameModeSelected` callback.

import 'package:flutter/material.dart';
import 'package:ping_pong/models/game_mode.dart';
import 'package:ping_pong/theme/app_theme.dart';
import 'package:ping_pong/widgets/neon_button.dart';

class CurtainScreen extends StatelessWidget {
  final bool gameHasStarted;
  final int score;
  final GameMode currentGameMode;
  final bool isSearchingOpponent;
  final Function(GameMode)? onGameModeSelected;

  const CurtainScreen({
    super.key,
    required this.gameHasStarted,
    required this.currentGameMode,
    this.score = 0,
    this.isSearchingOpponent = false,
    this.onGameModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      // Fades the whole menu out once the game starts.
      opacity: gameHasStarted ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 600),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surface, AppColors.background],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Header(),
                const SizedBox(height: AppSpacing.xl),
                _GameModePicker(
                  currentGameMode: currentGameMode,
                  onSelected: onGameModeSelected,
                ),
                if (isSearchingOpponent) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const _SearchingIndicator(),
                ],
                if (score > 0) ...[
                  const SizedBox(height: AppSpacing.xl),
                  _LastGameStats(score: score),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Game title and subtitle at the top of the menu.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.sports_tennis_rounded,
          color: AppColors.accent,
          size: 48,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text("PING PONG", style: AppTextStyles.screenTitle),
        const SizedBox(height: AppSpacing.md),
        const Text("CHOISISSEZ VOTRE MODE", style: AppTextStyles.sectionLabel),
      ],
    );
  }
}

/// Row of buttons for choosing SOLO vs MULTIJOUEUR.
class _GameModePicker extends StatelessWidget {
  final GameMode currentGameMode;
  final Function(GameMode)? onSelected;

  const _GameModePicker({required this.currentGameMode, this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        NeonButton(
          label: 'SOLO',
          icon: Icons.person_rounded,
          isSelected: currentGameMode == GameMode.SOLO,
          activeColor: AppColors.player,
          onPressed: () => onSelected?.call(GameMode.SOLO),
        ),
        NeonButton(
          label: 'MULTIJOUEUR',
          icon: Icons.groups_rounded,
          isSelected: currentGameMode == GameMode.MULTIJOUEUR,
          activeColor: AppColors.opponent,
          onPressed: () => onSelected?.call(GameMode.MULTIJOUEUR),
        ),
      ],
    );
  }
}

/// Spinner shown while matchmaking for an online opponent.
class _SearchingIndicator extends StatelessWidget {
  const _SearchingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            color: AppColors.accent,
            strokeWidth: 3,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text("Recherche d'adversaire...", style: AppTextStyles.sectionLabel),
      ],
    );
  }
}

/// Small stat card showing the previous game's score.
class _LastGameStats extends StatelessWidget {
  final int score;

  const _LastGameStats({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: const [AppColors.innerShadow],
      ),
      child: _Stat(label: 'SCORE', value: '$score', color: AppColors.player),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.hudLabel.copyWith(
            color: AppColors.text.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
