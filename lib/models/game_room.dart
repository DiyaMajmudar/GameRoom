import 'package:cloud_firestore/cloud_firestore.dart';

import 'game_type.dart';

class GameRoom {
  const GameRoom({
    required this.code,
    required this.gameType,
    required this.hostId,
    required this.hostName,
    required this.guestId,
    required this.guestName,
    required this.board,
    required this.turn,
    required this.status,
    required this.winner,
    required this.scoreX,
    required this.scoreO,
    required this.round,
    required this.rematchHost,
    required this.rematchGuest,
    required this.leftBy,
    required this.hostPick,
    required this.guestPick,
    required this.lastHostPick,
    required this.lastGuestPick,
    required this.lastRoundWinner,
    required this.rpsRoundNo,
    required this.roundsX,
    required this.roundsO,
  });

  final String code;
  final GameType gameType;
  final String hostId;
  final String hostName;
  final String guestId;
  final String guestName;
  final List<String> board;
  final String turn; // 'X' or 'O'
  final String status; // waiting, playing, finished
  final String winner; // '', 'X', 'O', 'draw'
  final int scoreX; // matches won by the host across rematches
  final int scoreO; // matches won by the guest across rematches
  final int round;
  final bool rematchHost;
  final bool rematchGuest;
  final String leftBy;

  // Rock Paper Scissors only.
  final String hostPick;
  final String guestPick;
  final String lastHostPick;
  final String lastGuestPick;
  final String lastRoundWinner; // '', 'X', 'O', 'draw'
  final int rpsRoundNo;
  final int roundsX;
  final int roundsO;

  bool get hasGuest => guestId.isNotEmpty;

  /// The host always plays X, the guest plays O.
  String symbolFor(String uid) => uid == hostId ? 'X' : 'O';

  factory GameRoom.fromMap(Map<String, dynamic> m) {
    return GameRoom(
      code: m['code'] as String? ?? '',
      gameType: GameType.fromId(m['gameType'] as String?),
      hostId: m['hostId'] as String? ?? '',
      hostName: m['hostName'] as String? ?? '',
      guestId: m['guestId'] as String? ?? '',
      guestName: m['guestName'] as String? ?? '',
      board: List<String>.from((m['board'] as List?) ?? const []),
      turn: m['turn'] as String? ?? 'X',
      status: m['status'] as String? ?? 'waiting',
      winner: m['winner'] as String? ?? '',
      scoreX: (m['scoreX'] as num?)?.toInt() ?? 0,
      scoreO: (m['scoreO'] as num?)?.toInt() ?? 0,
      round: (m['round'] as num?)?.toInt() ?? 1,
      rematchHost: m['rematchHost'] as bool? ?? false,
      rematchGuest: m['rematchGuest'] as bool? ?? false,
      leftBy: m['leftBy'] as String? ?? '',
      hostPick: m['hostPick'] as String? ?? '',
      guestPick: m['guestPick'] as String? ?? '',
      lastHostPick: m['lastHostPick'] as String? ?? '',
      lastGuestPick: m['lastGuestPick'] as String? ?? '',
      lastRoundWinner: m['lastRoundWinner'] as String? ?? '',
      rpsRoundNo: (m['rpsRoundNo'] as num?)?.toInt() ?? 0,
      roundsX: (m['roundsX'] as num?)?.toInt() ?? 0,
      roundsO: (m['roundsO'] as num?)?.toInt() ?? 0,
    );
  }

  /// Fields that are reset at the start of every round or rematch.
  static Map<String, dynamic> roundFields(GameType type) => {
    'board': List<String>.filled(type.cells, ''),
    'winner': '',
    'hostPick': '',
    'guestPick': '',
    'lastHostPick': '',
    'lastGuestPick': '',
    'lastRoundWinner': '',
    'rpsRoundNo': 0,
    'roundsX': 0,
    'roundsO': 0,
  };

  static Map<String, dynamic> initial({
    required String code,
    required GameType gameType,
    required String hostId,
    required String hostName,
  }) {
    return {
      ...roundFields(gameType),
      'code': code,
      'gameType': gameType.id,
      'hostId': hostId,
      'hostName': hostName,
      'guestId': '',
      'guestName': '',
      'turn': 'X',
      'status': 'waiting',
      'scoreX': 0,
      'scoreO': 0,
      'round': 1,
      'rematchHost': false,
      'rematchGuest': false,
      'leftBy': '',
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}