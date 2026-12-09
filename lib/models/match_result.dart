import 'package:cloud_firestore/cloud_firestore.dart';

import 'game_type.dart';

class MatchResult {
  const MatchResult({
    required this.gameType,
    required this.roomCode,
    required this.playerXId,
    required this.playerXName,
    required this.playerOId,
    required this.playerOName,
    required this.winner,
    required this.scoreX,
    required this.scoreO,
    required this.playedAt,
  });

  final GameType gameType;
  final String roomCode;
  final String playerXId;
  final String playerXName;
  final String playerOId;
  final String playerOName;
  final String winner; // 'X', 'O', 'draw'
  final int scoreX;
  final int scoreO;
  final DateTime playedAt;

  bool get isComputerGame => roomCode == 'COMPUTER';

  String get winnerName {
    if (winner == 'X') return playerXName;
    if (winner == 'O') return playerOName;
    return 'Draw';
  }

  Map<String, dynamic> toMap() => {
    'gameType': gameType.id,
    'roomCode': roomCode,
    'playerIds': [playerXId, playerOId],
    'playerXId': playerXId,
    'playerXName': playerXName,
    'playerOId': playerOId,
    'playerOName': playerOName,
    'winner': winner,
    'scoreX': scoreX,
    'scoreO': scoreO,
    'playedAt': Timestamp.fromDate(playedAt),
  };

  /// The row sent to Google Sheets.
  Map<String, dynamic> toJson() => {
    'game': gameType.title,
    'roomCode': roomCode,
    'mode': isComputerGame ? 'Computer' : 'Online',
    'playerX': playerXName,
    'playerO': playerOName,
    'winnerName': winnerName,
    'scoreX': scoreX,
    'scoreO': scoreO,
    'playedAt': playedAt.toUtc().toIso8601String(),
  };

  factory MatchResult.fromMap(Map<String, dynamic> m) {
    final ts = m['playedAt'];
    return MatchResult(
      gameType: GameType.fromId(m['gameType'] as String?),
      roomCode: m['roomCode'] as String? ?? '',
      playerXId: m['playerXId'] as String? ?? '',
      playerXName: m['playerXName'] as String? ?? '',
      playerOId: m['playerOId'] as String? ?? '',
      playerOName: m['playerOName'] as String? ?? '',
      winner: m['winner'] as String? ?? 'draw',
      scoreX: (m['scoreX'] as num?)?.toInt() ?? 0,
      scoreO: (m['scoreO'] as num?)?.toInt() ?? 0,
      playedAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  /// 'won', 'lost' or 'draw' from the point of view of [uid].
  String resultFor(String uid) {
    if (winner == 'draw') return 'draw';
    final iAmX = uid == playerXId;
    return (winner == 'X') == iAmX ? 'won' : 'lost';
  }

  String opponentNameFor(String uid) =>
      uid == playerXId ? playerOName : playerXName;
}