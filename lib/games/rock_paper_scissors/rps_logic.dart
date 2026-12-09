import 'dart:math';

class RpsLogic {
  static const List<String> moves = ['rock', 'paper', 'scissors'];

  /// Points needed to win a match.
  static const int winsNeeded = 5;

  static String emoji(String move) {
    switch (move) {
      case 'rock':
        return '✊';
      case 'paper':
        return '✋';
      case 'scissors':
        return '✌️';
      default:
        return '?';
    }
  }

  static String label(String move) {
    switch (move) {
      case 'rock':
        return 'Rock';
      case 'paper':
        return 'Paper';
      case 'scissors':
        return 'Scissors';
      default:
        return '';
    }
  }

  static bool beats(String a, String b) {
    return (a == 'rock' && b == 'scissors') ||
        (a == 'paper' && b == 'rock') ||
        (a == 'scissors' && b == 'paper');
  }

  /// 'X' if the first player wins, 'O' if the second wins, otherwise 'draw'.
  static String compare(String first, String second) {
    if (first == second) return 'draw';
    return beats(first, second) ? 'X' : 'O';
  }

  static String randomMove(Random random) =>
      moves[random.nextInt(moves.length)];
}