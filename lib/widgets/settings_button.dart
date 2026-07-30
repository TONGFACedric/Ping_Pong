// lib/widgets/settings_button.dart
//
// Top-right gear/close button. Opens connection settings when idle, or a
// "quit game?" confirmation while a game is in progress.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ping_pong/state/game_manager.dart';
import 'package:ping_pong/theme/app_theme.dart';

class SettingsButton extends StatefulWidget {
  const SettingsButton({super.key});

  @override
  State<SettingsButton> createState() => _SettingsButtonState();
}

class _SettingsButtonState extends State<SettingsButton> {
  late final TextEditingController _ipController;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final currentUrl = context
        .read<GameManager>()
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

  @override
  Widget build(BuildContext context) {
    final status = context.watch<GameManager>().state.status;
    final bool isPlaying = status == GameStatus.playing;

    return Positioned(
      top: AppSpacing.xs,
      right: AppSpacing.xs,
      child: Opacity(
        opacity: isPlaying ? 1.0 : 0.5,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: const [AppColors.innerShadow],
          ),
          child: IconButton(
            onPressed: isPlaying ? _showResetGameDialog : _showSettingsDialog,
            icon: Icon(
              isPlaying ? Icons.close_rounded : Icons.settings,
              color: AppColors.accent,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  void _showResetGameDialog() {
    final gameManager = context.read<GameManager>();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Quitter la partie ?',
            style: TextStyle(color: AppColors.player),
          ),
          content: const Text('Votre score sera perdu.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'ANNULER',
                style: TextStyle(color: AppColors.accent),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                gameManager.resetGame();
              },
              child: const Text(
                'QUITTER',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => _buildSettingsDialogContent(),
        );
      },
    );
  }

  Widget _buildSettingsDialogContent() {
    return AlertDialog(
      title: const Text('Paramètres de Connexion'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ipController,
            style: const TextStyle(color: AppColors.text),
            decoration: InputDecoration(
              labelText: 'Adresse IP du Serveur (ex: 192.168.1.100:8080)',
              hintText: 'La partie ws://.../ws sera ajoutée automatiquement.',
              labelStyle: const TextStyle(color: AppColors.accent),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.accent.withValues(alpha: 0.5),
                ),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.accent),
              ),
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          if (_isTesting)
            const Row(
              children: [
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Text('Test de connexion en cours...'),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isTesting ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'ANNULER',
            style: TextStyle(color: AppColors.error),
          ),
        ),
        TextButton(
          onPressed: _isTesting ? null : _testConnection,
          child: const Text(
            'TESTER',
            style: TextStyle(color: AppColors.opponent),
          ),
        ),
      ],
    );
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);

    final gameManager = context.read<GameManager>();
    gameManager.setServerUrl(_ipController.text);
    final bool connected = await gameManager.testConnection();

    setState(() => _isTesting = false);

    if (!mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              connected ? Icons.check_circle : Icons.error,
              color: connected ? AppColors.opponent : AppColors.error,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              connected ? 'Connexion réussie!' : 'Échec de connexion',
              style: const TextStyle(color: AppColors.text),
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
