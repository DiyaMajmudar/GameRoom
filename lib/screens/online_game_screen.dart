import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../games/connect_four/connect_four_logic.dart';
import '../games/tic_tac_toe/ttt_logic.dart';
import '../models/game_room.dart';
import '../models/game_type.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/board_views.dart';
import '../widgets/room_kit.dart';
import 'result_screen.dart';

class OnlineGameScreen extends StatefulWidget {
  const OnlineGameScreen({super.key});

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  bool _seenRoom = false;
  bool _leaving = false;
  bool _resultReady = false;
  bool _resultScheduled = false;

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    await context.read<GameProvider>().leave();
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _confirmLeave() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Leave this match?'),
        content: const Text('Your friend will be told that you left.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (ok == true) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final room = provider.room;

    if (room != null) _seenRoom = true;

    // The room was deleted: go back to the games page.
    if (room == null && _seenRoom && !_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      });
    }

    Widget content;
    if (room == null) {
      content = const Center(
        child: CircularProgressIndicator(color: RoomColors.gold),
      );
    } else if (provider.opponentLeft && room.status != 'finished') {
      content = _leftView(room);
    } else if (room.status == 'finished') {
      // Show the final board for a moment, then the result page.
      if (!_resultScheduled) {
        _resultScheduled = true;
        Future.delayed(const Duration(milliseconds: 1400), () {
          if (mounted) setState(() => _resultReady = true);
        });
      }
      content = _resultReady
          ? _resultView(provider, room)
          : _scene(provider, room, interactive: false);
    } else {
      _resultScheduled = false;
      _resultReady = false;
      content = _scene(provider, room, interactive: true);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (room == null || room.status == 'finished') {
          _leave();
        } else {
          _confirmLeave();
        }
      },
      child: Scaffold(body: RoomBackground(child: content)),
    );
  }

  // ---------------- Opponent left ----------------

  Widget _leftView(GameRoom room) {
    return Column(
      children: [
        Expanded(
          child: CenteredScroll(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: RoomColors.pink.withValues(alpha: 0.16),
                  ),
                  child: const Icon(Icons.person_off_rounded,
                      size: 48, color: RoomColors.pink),
                ),
                const SizedBox(height: 16),
                Text('Your friend left', style: RoomText.title(size: 26)),
                const SizedBox(height: 6),
                Text('The match has ended.', style: RoomText.body()),
              ],
            ),
          ),
        ),
        RoomFooter(
          children: [
            RoomButton(
              text: 'Back to games',
              icon: Icons.home_rounded,
              onPressed: _leave,
            ),
          ],
        ),
      ],
    );
  }

  // ---------------- Result ----------------

  Widget _resultView(GameProvider p, GameRoom room) {
    final meSym = p.mySymbol;
    final outcome = room.winner == 'draw'
        ? 'draw'
        : room.winner == meSym
        ? 'won'
        : 'lost';
    final myScore = p.isHost ? room.scoreX : room.scoreO;
    final oppScore = p.isHost ? room.scoreO : room.scoreX;
    final oppName = p.opponentName;

    final myRematch = p.isHost ? room.rematchHost : room.rematchGuest;
    final oppRematch = p.isHost ? room.rematchGuest : room.rematchHost;

    String? note;
    if (p.opponentLeft) {
      note = '$oppName left the match.';
    } else if (myRematch) {
      note = 'Waiting for $oppName to accept...';
    } else if (oppRematch) {
      note = '$oppName wants a rematch!';
    }

    return ResultView(
      game: room.gameType,
      outcome: outcome,
      opponentName: oppName,
      mode: 'Online',
      series: '$myScore - $oppScore',
      primaryLabel: myRematch ? 'Waiting...' : 'Rematch',
      onPrimary: (p.opponentLeft || myRematch) ? null : p.rematch,
      onHome: _leave,
      note: note,
    );
  }

  // ---------------- The board ----------------

  Widget _scene(GameProvider p, GameRoom room, {required bool interactive}) {
    final game = room.gameType;
    final isRps = game == GameType.rockPaperScissors;
    final finished = room.status == 'finished';

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: RoomHeader(
            title: game.title,
            onBack: finished ? _leave : _confirmLeave,
            trailing: GameChip(label: room.code, color: game.color),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: isRps
                ? _rpsScene(p, room, interactive)
                : _gridScene(p, room, interactive),
          ),
        ),
        RoomFooter(
          children: [
            RoomGhostButton(
              text: 'Leave match',
              icon: Icons.logout_rounded,
              onPressed: finished ? _leave : _confirmLeave,
            ),
          ],
        ),
      ],
    );
  }

  Widget _gridScene(GameProvider p, GameRoom room, bool interactive) {
    final game = room.gameType;
    final meSym = p.mySymbol;
    final oppSym = meSym == 'X' ? 'O' : 'X';
    final myName = p.isHost ? room.hostName : room.guestName;
    final oppName = p.opponentName;
    final myScore = p.isHost ? room.scoreX : room.scoreO;
    final oppScore = p.isHost ? room.scoreO : room.scoreX;
    final finished = room.status == 'finished';
    final myTurn = p.isMyTurn;

    String turnText;
    Color turnColor = game.color;
    if (finished) {
      if (room.winner == 'draw') {
        turnText = "It's a draw";
        turnColor = RoomColors.muted;
      } else if (room.winner == meSym) {
        turnText = 'You won!';
      } else {
        turnText = '$oppName won';
        turnColor = RoomColors.pink;
      }
    } else if (myTurn) {
      turnText = 'Your turn';
    } else {
      turnText = "$oppName's turn";
      turnColor = RoomColors.muted;
    }

    final winLine = finished && room.winner != 'draw'
        ? (game == GameType.connectFour
        ? ConnectFourLogic.winningLine(room.board)
        : TicTacToeLogic.winningLine(room.board)) ??
        const <int>[]
        : const <int>[];

    final enabled = interactive && myTurn;

    return Column(
      children: [
        PlayerBar(
          game: game,
          left: PlayerSide(
            name: myName,
            note: 'You',
            symbol: meSym,
            score: myScore,
          ),
          right: PlayerSide(
            name: oppName,
            note: 'Friend',
            symbol: oppSym,
            score: oppScore,
          ),
          leftActive: !finished && myTurn,
          rightActive: !finished && !myTurn,
        ),
        const SizedBox(height: 14),
        Text(
          turnText,
          style: RoomText.heading(size: 17).copyWith(color: turnColor),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Center(
            child: game == GameType.connectFour
                ? ConnectFourBoardView(
              board: room.board,
              winLine: winLine,
              enabled: enabled,
              onColumnTap: (col) => p.makeMove(col),
            )
                : TicTacToeBoardView(
              board: room.board,
              winLine: winLine,
              enabled: enabled,
              onTap: (i) => p.makeMove(i),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rpsScene(GameProvider p, GameRoom room, bool interactive) {
    final meSym = p.mySymbol;
    final myScore = p.isHost ? room.roundsX : room.roundsO;
    final oppScore = p.isHost ? room.roundsO : room.roundsX;
    final myLast = p.isHost ? room.lastHostPick : room.lastGuestPick;
    final oppLast = p.isHost ? room.lastGuestPick : room.lastHostPick;

    String lastResult = '';
    if (room.lastRoundWinner == 'draw') {
      lastResult = 'draw';
    } else if (room.lastRoundWinner.isNotEmpty) {
      lastResult = room.lastRoundWinner == meSym ? 'won' : 'lost';
    }

    final playing = room.status == 'playing';
    return RpsArea(
      oppName: p.opponentName,
      myScore: myScore,
      oppScore: oppScore,
      round: room.rpsRoundNo + 1,
      myLast: myLast,
      oppLast: oppLast,
      lastResult: lastResult,
      myPending: p.myPendingPick,
      waiting: playing && p.iHavePicked,
      enabled: interactive && playing && !p.iHavePicked,
      onPick: (move) => p.submitRpsPick(move),
    );
  }
}