import 'dart:math';

class TicTacToeLogic {
  static const List<List<int>> lines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static List<int>? winningLine(List<String> board) {
    for (final line in lines) {
      final a = board[line[0]];
      if (a.isNotEmpty && a == board[line[1]] && a == board[line[2]]) {
        return line;
      }
    }
    return null;
  }

  /// Returns 'X', 'O', 'draw', or '' if the game is still going.
  static String check(List<String> board) {
    final line = winningLine(board);
    if (line != null) return board[line[0]];
    if (!board.contains('')) return 'draw';
    return '';
  }

  /// Computer move: win, block, centre, corner, otherwise random.
  /// One move in five is random so the computer can be beaten.
  static int pickMove(
      List<String> board,
      String me,
      String other,
      Random random,
      ) {
    final empty = [
      for (var i = 0; i < 9; i++)
        if (board[i].isEmpty) i,
    ];
    if (random.nextInt(100) < 20) {
      return empty[random.nextInt(empty.length)];
    }
    final win = _lineMove(board, me);
    if (win != null) return win;
    final block = _lineMove(board, other);
    if (block != null) return block;
    if (board[4].isEmpty) return 4;
    final corners = [0, 2, 6, 8].where((i) => board[i].isEmpty).toList();
    if (corners.isNotEmpty) return corners[random.nextInt(corners.length)];
    return empty[random.nextInt(empty.length)];
  }

  static int? _lineMove(List<String> board, String symbol) {
    for (final line in lines) {
      final cells = line.map((i) => board[i]).toList();
      if (cells.where((c) => c == symbol).length == 2 && cells.contains('')) {
        return line[cells.indexOf('')];
      }
    }
    return null;
  }
}