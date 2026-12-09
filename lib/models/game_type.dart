import 'package:flutter/material.dart';

import '../utils/room_theme.dart';

enum GameType {
  ticTacToe(
    id: 'tictactoe',
    title: 'Tic-Tac-Toe',
    subtitle: 'Three in a row wins',
    icon: Icons.close_rounded,
    cells: 9,
  ),
  connectFour(
    id: 'connect4',
    title: 'Connect Four',
    subtitle: 'Drop discs, line up four',
    icon: Icons.radio_button_checked_rounded,
    cells: 42,
  ),
  rockPaperScissors(
    id: 'rps',
    title: 'Rock Paper Scissors',
    subtitle: 'First to 5 points',
    icon: Icons.back_hand_rounded,
    cells: 0,
  );

  const GameType({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.cells,
  });

  /// Saved in Firebase.
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  /// Number of board cells (0 for Rock Paper Scissors).
  final int cells;

  /// The accent colour of this game.
  Color get color {
    switch (this) {
      case GameType.ticTacToe:
        return RoomColors.teal;
      case GameType.connectFour:
        return RoomColors.pink;
      case GameType.rockPaperScissors:
        return RoomColors.blue;
    }
  }

  String get goal {
    switch (this) {
      case GameType.ticTacToe:
        return 'Place three of your marks in a straight line before your '
            'opponent does.';
      case GameType.connectFour:
        return 'Connect four of your discs in a row before your opponent does.';
      case GameType.rockPaperScissors:
        return 'Be the first player to score 5 points.';
    }
  }

  /// Five rules shown on the How to play page.
  List<String> get rules {
    switch (this) {
      case GameType.ticTacToe:
        return const [
          'Two players take turns. X (teal) plays first and O (white) plays '
              'second.',
          'On your turn, tap an empty square to place your mark.',
          'Get three of your marks in a row, across, down or diagonally, to '
              'win the round.',
          'If all nine squares are full and nobody has a line, the round is '
              'a draw.',
          'Play online with a friend using a room code, or practise against '
              'the computer.',
        ];
      case GameType.connectFour:
        return const [
          'Two players take turns. Pink discs and yellow discs share a grid '
              'of 7 columns and 6 rows.',
          'On your turn, tap a column. Your disc drops to the lowest empty '
              'spot in it.',
          'Connect four of your discs in a row, across, down or diagonally, '
              'to win.',
          'Block your opponent\'s lines while you build your own.',
          'If the grid fills up with no four in a row, the round is a draw.',
        ];
      case GameType.rockPaperScissors:
        return const [
          'Both players choose Rock, Paper or Scissors at the same time.',
          'Rock beats Scissors, Scissors beats Paper, and Paper beats Rock.',
          'Choices stay hidden until both players have picked, then both are '
              'revealed together.',
          'Win a round to score 1 point. A draw scores nothing, so you play '
              'again.',
          'The first player to reach 5 points wins the match.',
        ];
    }
  }

  static GameType fromId(String? id) {
    return GameType.values.firstWhere(
          (g) => g.id == id,
      orElse: () => GameType.ticTacToe,
    );
  }
}