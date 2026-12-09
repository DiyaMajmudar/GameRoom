import 'dart:math';

/// Board is 7 columns x 6 rows, stored row by row (index = row * 7 + column).
/// Row 0 is the top row.
class ConnectFourLogic {
  static const int columns = 7;
  static const int rows = 6;

  /// The cell a disc dropped in [column] lands in, or -1 if the column is full.
  static int dropCell(List<String> board, int column) {
    if (column < 0 || column >= columns) return -1;
    for (var r = rows - 1; r >= 0; r--) {
      final i = r * columns + column;
      if (board[i].isEmpty) return i;
    }
    return -1;
  }

  /// The four winning cells, or null.
  static List<int>? winningLine(List<String> board) {
    const directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final start = board[r * columns + c];
        if (start.isEmpty) continue;
        for (final d in directions) {
          final cells = <int>[];
          for (var k = 0; k < 4; k++) {
            final rr = r + d[0] * k;
            final cc = c + d[1] * k;
            if (rr < 0 || rr >= rows || cc < 0 || cc >= columns) break;
            if (board[rr * columns + cc] != start) break;
            cells.add(rr * columns + cc);
          }
          if (cells.length == 4) return cells;
        }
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

  /// Computer move (a column): win, block, avoid giving a win, prefer centre.
  /// One move in seven is random so the computer can be beaten.
  static int pickColumn(
      List<String> board,
      String me,
      String other,
      Random random,
      ) {
    final open = [
      for (var c = 0; c < columns; c++)
        if (dropCell(board, c) >= 0) c,
    ];
    if (random.nextInt(100) < 15) {
      return open[random.nextInt(open.length)];
    }

    bool wins(int column, String symbol) {
      final cell = dropCell(board, column);
      final test = List<String>.from(board)..[cell] = symbol;
      return winningLine(test) != null;
    }

    for (final c in open) {
      if (wins(c, me)) return c;
    }
    for (final c in open) {
      if (wins(c, other)) return c;
    }

    // Skip columns where my disc lets the opponent win right on top of it.
    final safe = open.where((c) {
      final cell = dropCell(board, c);
      final test = List<String>.from(board)..[cell] = me;
      final above = dropCell(test, c);
      if (above < 0) return true;
      final after = List<String>.from(test)..[above] = other;
      return winningLine(after) == null;
    }).toList();

    final pool = safe.isEmpty ? open : safe;
    const preferred = [3, 2, 4, 1, 5, 0, 6];
    for (final c in preferred) {
      if (pool.contains(c)) return c;
    }
    return pool.first;
  }
}