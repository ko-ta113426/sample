import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/difficulty.dart';
import '../providers/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/number_pad.dart';
import '../widgets/sudoku_grid.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _game;
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    _game = GameState();
    _game.addListener(_onGameStateChanged);
    _game.startNewGame(widget.difficulty);
  }

  void _onGameStateChanged() {
    if ((_game.isGameOver || _game.isCompleted) && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showResultDialog());
    }
  }

  void _showResultDialog() {
    if (!mounted) return;
    final won = _game.isCompleted;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          won ? 'クリア!' : 'ゲームオーバー',
          style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
        ),
        content: Text(
          won
              ? 'クリアタイム: ${_game.formattedTime}'
              : 'ミスが${GameState.maxMistakes}回になりました。',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('ホームへ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _dialogShown = false;
              _game.restart();
            },
            child: const Text('もう一度'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _game.removeListener(_onGameStateChanged);
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameState>.value(
      value: _game,
      child: Scaffold(
        appBar: AppBar(
          title: Text('数独 - ${widget.difficulty.label}'),
          actions: [
            Consumer<GameState>(
              builder: (context, game, _) => IconButton(
                icon: Icon(game.isPaused ? Icons.play_arrow : Icons.pause),
                onPressed: game.isLoading || game.isGameOver || game.isCompleted
                    ? null
                    : game.togglePause,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Consumer<GameState>(
            builder: (context, game, _) {
              if (game.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  children: [
                    _StatusBar(game: game),
                    const SizedBox(height: 12),
                    Expanded(
                      child: game.isPaused
                          ? _PauseOverlay(onResume: game.togglePause)
                          : const _BoardAndPad(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BoardAndPad extends StatelessWidget {
  const _BoardAndPad();

  static const double _spacing = 20;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padHeightFactor = 1 / 9 / NumberPad.buttonAspectRatio;
        var gridSize =
            (constraints.maxHeight - _spacing) / (1 + padHeightFactor);
        gridSize = gridSize.clamp(0, constraints.maxWidth);
        final padHeight = gridSize * padHeightFactor;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: gridSize, height: gridSize, child: const SudokuGrid()),
            const SizedBox(height: _spacing),
            SizedBox(width: gridSize, height: padHeight, child: const NumberPad()),
          ],
        );
      },
    );
  }
}

class _StatusBar extends StatelessWidget {
  final GameState game;

  const _StatusBar({required this.game});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _InfoChip(icon: Icons.timer_outlined, label: game.formattedTime),
        _InfoChip(
          icon: Icons.error_outline,
          label: 'ミス ${game.mistakes}/${GameState.maxMistakes}',
          highlight: game.mistakes > 0,
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _InfoChip({required this.icon, required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final color = highlight ? AppColors.errorText : AppColors.primaryDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;

  const _PauseOverlay({required this.onResume});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pause_circle_filled, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            const Text(
              '一時停止中',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.play_arrow),
              label: const Text('再開する'),
            ),
          ],
        ),
      ),
    );
  }
}
