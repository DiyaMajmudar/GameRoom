import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../games/connect_four/connect_four_logic.dart';
import '../games/rock_paper_scissors/rps_logic.dart';
import '../games/tic_tac_toe/ttt_logic.dart';
import '../models/game_room.dart';
import '../models/game_type.dart';
import '../models/match_result.dart';
import '../utils/room_code_generator.dart';
import 'sheets_service.dart';

class JoinResult {
  const JoinResult({this.error, this.gameType});

  final String? error;
  final GameType? gameType;
}

class FirebaseService {
  // Getters (not fields) so the app can start even if Firebase is missing.
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection('rooms');
  CollectionReference<Map<String, dynamic>> get _matches =>
      _db.collection('matches');

  Future<String> ensureSignedIn() async {
    final user = _auth.currentUser ?? (await _auth.signInAnonymously()).user;
    return user!.uid;
  }

  Future<String> createRoom({
    required String uid,
    required String name,
    required GameType gameType,
  }) async {
    for (var i = 0; i < 10; i++) {
      final code = RoomCodeGenerator.generate();
      final ref = _rooms.doc(code);
      if ((await ref.get()).exists) continue;
      await ref.set(
        GameRoom.initial(
          code: code,
          gameType: gameType,
          hostId: uid,
          hostName: name,
        ),
      );
      return code;
    }
    throw Exception('Could not create a room');
  }

  Stream<GameRoom?> watchRoom(String code) {
    return _rooms.doc(code).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : GameRoom.fromMap(data);
    });
  }

  Future<JoinResult> joinRoom({
    required String code,
    required String uid,
    required String name,
  }) async {
    final ref = _rooms.doc(code);
    String? error;
    GameType? game;
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) {
        error = 'Game not found. Check the code.';
        return;
      }
      final room = GameRoom.fromMap(data);
      if (room.hostId == uid) {
        error = "That's your own room.";
        return;
      }
      if (room.hasGuest || room.status != 'waiting') {
        error = 'That game already started.';
        return;
      }
      game = room.gameType;
      tx.update(ref, {
        'guestId': uid,
        'guestName': name,
        'status': 'playing',
      });
    });
    return JoinResult(error: error, gameType: game);
  }

  /// Tic-Tac-Toe: [index] is the cell (0-8).
  /// Connect Four: [index] is the column (0-6).
  Future<void> makeMove({
    required String code,
    required String uid,
    required int index,
  }) async {
    final ref = _rooms.doc(code);
    MatchResult? finished;

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return;
      final room = GameRoom.fromMap(data);

      final symbol = room.symbolFor(uid);
      if (room.status != 'playing' || room.turn != symbol) return;

      var cell = index;
      String Function(List<String>) check = TicTacToeLogic.check;

      if (room.gameType == GameType.connectFour) {
        cell = ConnectFourLogic.dropCell(room.board, index);
        if (cell < 0) return;
        check = ConnectFourLogic.check;
      } else if (room.gameType == GameType.ticTacToe) {
        if (index < 0 ||
            index >= room.board.length ||
            room.board[index].isNotEmpty) {
          return;
        }
      } else {
        return;
      }

      final board = List<String>.from(room.board)..[cell] = symbol;
      final winner = check(board);
      final update = <String, dynamic>{'board': board};

      if (winner.isEmpty) {
        update['turn'] = symbol == 'X' ? 'O' : 'X';
      } else {
        finished = _finish(tx, room, update, winner);
      }
      tx.update(ref, update);
    });

    final match = finished;
    if (match != null) SheetsService.saveMatch(match);
  }

  Future<void> submitRpsPick({
    required String code,
    required String uid,
    required String pick,
  }) async {
    if (!RpsLogic.moves.contains(pick)) return;
    final ref = _rooms.doc(code);
    MatchResult? finished;

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return;
      final room = GameRoom.fromMap(data);
      if (room.gameType != GameType.rockPaperScissors ||
          room.status != 'playing') {
        return;
      }

      final isHost = uid == room.hostId;
      var hostPick = room.hostPick;
      var guestPick = room.guestPick;
      if (isHost) {
        if (hostPick.isNotEmpty) return;
        hostPick = pick;
      } else {
        if (guestPick.isNotEmpty) return;
        guestPick = pick;
      }

      // Waiting for the other player.
      if (hostPick.isEmpty || guestPick.isEmpty) {
        tx.update(ref, {'hostPick': hostPick, 'guestPick': guestPick});
        return;
      }

      // Both picked: resolve the round.
      final result = RpsLogic.compare(hostPick, guestPick);
      final roundsX = room.roundsX + (result == 'X' ? 1 : 0);
      final roundsO = room.roundsO + (result == 'O' ? 1 : 0);
      final update = <String, dynamic>{
        'hostPick': '',
        'guestPick': '',
        'lastHostPick': hostPick,
        'lastGuestPick': guestPick,
        'lastRoundWinner': result,
        'rpsRoundNo': room.rpsRoundNo + 1,
        'roundsX': roundsX,
        'roundsO': roundsO,
      };

      if (roundsX >= RpsLogic.winsNeeded || roundsO >= RpsLogic.winsNeeded) {
        final winner = roundsX >= RpsLogic.winsNeeded ? 'X' : 'O';
        finished = _finish(tx, room, update, winner);
      }
      tx.update(ref, update);
    });

    final match = finished;
    if (match != null) SheetsService.saveMatch(match);
  }

  /// Marks the room finished and saves the match. Returns the saved match.
  MatchResult _finish(
      Transaction tx,
      GameRoom room,
      Map<String, dynamic> update,
      String winner,
      ) {
    final scoreX = room.scoreX + (winner == 'X' ? 1 : 0);
    final scoreO = room.scoreO + (winner == 'O' ? 1 : 0);
    update['status'] = 'finished';
    update['winner'] = winner;
    update['scoreX'] = scoreX;
    update['scoreO'] = scoreO;

    final match = MatchResult(
      gameType: room.gameType,
      roomCode: room.code,
      playerXId: room.hostId,
      playerXName: room.hostName,
      playerOId: room.guestId,
      playerOName: room.guestName,
      winner: winner,
      scoreX: scoreX,
      scoreO: scoreO,
      playedAt: DateTime.now(),
    );
    tx.set(_matches.doc(), match.toMap());
    return match;
  }

  Future<void> requestRematch({
    required String code,
    required String uid,
  }) async {
    final ref = _rooms.doc(code);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return;
      final room = GameRoom.fromMap(data);
      if (room.status != 'finished') return;

      final isHost = uid == room.hostId;
      final host = isHost ? true : room.rematchHost;
      final guest = isHost ? room.rematchGuest : true;

      if (host && guest) {
        final nextRound = room.round + 1;
        tx.update(ref, {
          ...GameRoom.roundFields(room.gameType),
          'turn': nextRound.isOdd ? 'X' : 'O',
          'status': 'playing',
          'rematchHost': false,
          'rematchGuest': false,
          'round': nextRound,
        });
      } else {
        tx.update(ref, {'rematchHost': host, 'rematchGuest': guest});
      }
    });
  }

  Future<void> leaveRoom({required String code, required String uid}) async {
    final ref = _rooms.doc(code);
    try {
      final data = (await ref.get()).data();
      if (data == null) return;
      final room = GameRoom.fromMap(data);
      if (room.status == 'waiting') {
        await ref.delete();
      } else {
        await ref.update({'leftBy': uid});
      }
    } catch (_) {
      // Leaving should never throw at the user.
    }
  }

  /// Saves one finished match played against the computer.
  Future<void> saveComputerMatch({
    required GameType gameType,
    required String uid,
    required String name,
    required String winner,
    required int scoreX,
    required int scoreO,
  }) async {
    final match = MatchResult(
      gameType: gameType,
      roomCode: 'COMPUTER',
      playerXId: uid,
      playerXName: name,
      playerOId: 'computer',
      playerOName: 'Computer',
      winner: winner,
      scoreX: scoreX,
      scoreO: scoreO,
      playedAt: DateTime.now(),
    );
    await _matches.add(match.toMap());
    SheetsService.saveMatch(match);
  }

  Future<List<MatchResult>> fetchMatches(String uid) async {
    final snap =
    await _matches.where('playerIds', arrayContains: uid).get();
    final list = snap.docs.map((d) => MatchResult.fromMap(d.data())).toList();
    list.sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return list;
  }
}