import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/game_room.dart';
import '../models/game_type.dart';
import '../models/match_result.dart';
import '../services/firebase_service.dart';

class GameProvider extends ChangeNotifier {
  GameProvider({FirebaseService? service})
      : _service = service ?? FirebaseService();

  final FirebaseService _service;

  String _playerName = '';
  String? _uid;
  String? _roomCode;
  GameRoom? _room;
  StreamSubscription<GameRoom?>? _sub;

  String get playerName => _playerName;
  String get uid => _uid ?? '';
  String? get roomCode => _roomCode;
  GameRoom? get room => _room;

  bool get isHost {
    final r = _room;
    return r != null && r.hostId == uid;
  }

  String get mySymbol => _room?.symbolFor(uid) ?? '';

  String get opponentName {
    final r = _room;
    if (r == null) return '';
    return isHost ? r.guestName : r.hostName;
  }

  bool get isMyTurn {
    final r = _room;
    return r != null && r.status == 'playing' && r.turn == r.symbolFor(uid);
  }

  bool get opponentLeft {
    final r = _room;
    return r != null && r.leftBy.isNotEmpty && r.leftBy != uid;
  }

  /// Rock Paper Scissors: my pick that is waiting for the other player.
  String get myPendingPick {
    final r = _room;
    if (r == null) return '';
    return isHost ? r.hostPick : r.guestPick;
  }

  bool get iHavePicked => myPendingPick.isNotEmpty;

  void setPlayerName(String name) {
    _playerName = name.trim();
    notifyListeners();
  }

  Future<String> _ensureUid() async => _uid ??= await _service.ensureSignedIn();

  Future<void> createGame(GameType gameType) async {
    final id = await _ensureUid();
    final code = await _service.createRoom(
      uid: id,
      name: _playerName,
      gameType: gameType,
    );
    _listen(code);
  }

  Future<JoinResult> joinGame(String code) async {
    final id = await _ensureUid();
    final clean = code.trim().toUpperCase();
    final result = await _service.joinRoom(
      code: clean,
      uid: id,
      name: _playerName,
    );
    if (result.error == null) _listen(clean);
    return result;
  }

  void _listen(String code) {
    _sub?.cancel();
    _roomCode = code;
    _room = null;
    _sub = _service.watchRoom(code).listen((r) {
      _room = r;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> makeMove(int index) async {
    final code = _roomCode;
    if (code == null || !isMyTurn) return;
    await _service.makeMove(code: code, uid: uid, index: index);
  }

  Future<void> submitRpsPick(String pick) async {
    final code = _roomCode;
    if (code == null || iHavePicked) return;
    await _service.submitRpsPick(code: code, uid: uid, pick: pick);
  }

  Future<void> rematch() async {
    final code = _roomCode;
    if (code == null) return;
    await _service.requestRematch(code: code, uid: uid);
  }

  Future<void> leave() async {
    final code = _roomCode;
    await _sub?.cancel();
    _sub = null;
    _roomCode = null;
    _room = null;
    if (code != null) {
      await _service.leaveRoom(code: code, uid: uid);
    }
    notifyListeners();
  }

  /// Saves a finished match played against the computer.
  Future<void> saveComputerMatch({
    required GameType gameType,
    required String winner,
    required int humanScore,
    required int computerScore,
  }) async {
    try {
      final id = await _ensureUid();
      await _service.saveComputerMatch(
        gameType: gameType,
        uid: id,
        name: _playerName,
        winner: winner,
        scoreX: humanScore,
        scoreO: computerScore,
      );
    } catch (_) {
      // Saving a solo match must never interrupt the game.
    }
  }

  Future<List<MatchResult>> loadMatches() async {
    final id = await _ensureUid();
    return _service.fetchMatches(id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}