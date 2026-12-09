import 'package:flutter/material.dart';

import '../models/game_type.dart';

/// A small illustrated tile for each game (used in the splash, lobby,
/// rules page and statistics).
class GameArt extends StatelessWidget {
  const GameArt({super.key, required this.game, this.size = 56});

  final GameType game;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = game.color;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: _art(),
    );
  }

  Widget _art() {
    switch (game) {
      case GameType.ticTacToe:
        return _grid(
          3,
          3,
          ['X', '', 'O', '', 'X', '', 'O', '', 'X'],
          discs: false,
        );
      case GameType.connectFour:
        return _grid(
          5,
          4,
          [
            '', '', '', '', '', //
            '', '', 'O', '', '',
            '', 'X', 'X', 'O', '',
            'X', 'O', 'X', 'O', 'X',
          ],
          discs: true,
        );
      case GameType.rockPaperScissors:
        return const Center(
          child: FittedBox(
            child: Text('✊✋✌️', style: TextStyle(fontSize: 24)),
          ),
        );
    }
  }

  Widget _grid(int cols, int rows, List<String> marks, {required bool discs}) {
    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < cols; c++)
                  Expanded(child: _cell(marks[r * cols + c], discs)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(String mark, bool disc) {
    final Color markColor = mark == 'X'
        ? const Color(0xFF4C9AFF)
        : const Color(0xFFFF9F43);

    if (disc) {
      return Padding(
        padding: EdgeInsets.all(size * 0.012),
        child: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: mark.isEmpty
                    ? Colors.white.withValues(alpha: 0.08)
                    : markColor,
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Text(
            mark,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: markColor,
            ),
          ),
        ),
      ),
    );
  }
}