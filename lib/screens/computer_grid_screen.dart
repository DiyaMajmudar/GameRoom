import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../games/connect_four/connect_four_logic.dart';
import '../games/tic_tac_toe/ttt_logic.dart';
import '../models/game_type.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/board_views.dart';
import '../widgets/room_kit.dart';
import 'result_screen.dart';

class ComputerGridScreen extends StatefulWidget {
  final GameType gameType;

  const ComputerGridScreen({super.key, required this.gameType});

  @override
  State<ComputerGridScreen> createState() => _ComputerGridScreenState();
}

class _ComputerGridScreenState extends State<ComputerGridScreen> {
  final Random _random = Random();

  late List<String> _board;
  String _turn = 'X'; // the human is X and always starts
  String _winner = '';
  bool _thinking = false;
  bool _resultReady = false;
  int _humanWins = 0;
  int _computerWins = 0;
  int _token = 0; // ignores delayed callbacks from an old round

  bool get _isC4 => widget.gameType == GameType.connectFour;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _token++;
    _board = List<String>.filled(widget.gameType.cells, '');
    _turn = 'X';
    _winner = '';
    _thinking = false;
    _resultReady = false;
  }

  void _humanMove(int index) {
    if (_winner.isNotEmpty || _thinking || _turn != 'X') return;

    var cell = index;
    if (_isC4) {
      cell = ConnectFourLogic.dropCell(_board, index);
      if (cell < 0) return;
    } else if (_board[index].isNotEmpty) {
      return;
    }

    setState(() => _board[cell] = 'X');
    _afterMove('X');
  }

  void _afterMove(String who) {
    final result = _isC4
        ? ConnectFourLogic.check(_board)
        : TicTacToeLogic.check(_board);
    if (result.isNotEmpty) {
      _finish(result);
      return;
    }
    if (who == 'X') {
      setState(() {
        _turn = 'O';
        _thinking = true;
      });
      final token = _token;
      Future.delayed(const Duration(milliseconds: 650), () {
        if (!mounted || token != _token) return;
        _computerMove();
      });
    } else {
      setState(() {
        _turn = 'X';
        _thinking = false;
      });
    }
  }

  void _computerMove() {
    int cell;
    if (_isC4) {
      final col = ConnectFourLogic.pickColumn(_board, 'O', 'X', _random);
      cell = ConnectFourLogic.dropCell(_board, col);
    } else {
      cell = TicTacToeLogic.pickMove(_board, 'O', 'X', _random);
    }
    if (cell < 0) return;
    setState(() {
      _board[cell] = 'O';
      _thinking = false;
    });
    _afterMove('O');
  }

  void _finish(String winner) {
    setState(() {
      _winner = winner;
      _thinking = false;
      if (winner == 'X') _humanWins++;
      if (winner == 'O') _computerWins++;
    });

    // Saves to Firebase and Google Sheets. Never interrupts the game.
    context.read<GameProvider>().saveComputerMatch(
      gameType: widget.gameType,
      winner: winner,
      humanScore: _humanWins,
      computerScore: _computerWins,
    );

    final token = _token;
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted || token != _token) return;
      setState(() => _resultReady = true);
    });
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final game = widget.gameType;
    final name = context.watch<GameProvider>().playerName;

    if (_resultReady) {
      final outcome = _winner == 'X'
          ? 'won'
          : _winner == 'O'
          ? 'lost'
          : 'draw';
      return Scaffold(
        body: RoomBackground(
          child: ResultView(
            game: game,
            outcome: outcome,
            opponentName: 'Computer',
            mode: 'Computer',
            series: '$_humanWins - $_computerWins',
            primaryLabel: 'Play again',
            onPrimary: () => setState(_reset),
            onHome: _home,
          ),
        ),
      );
    }

    final finished = _winner.isNotEmpty;
    String turnText;
    Color turnColor = game.color;
    if (finished) {
      if (_winner == 'draw') {
        turnText = "It's a draw";
        turnColor = RoomColors.muted;
      } else if (_winner == 'X') {
        turnText = 'You won!';
      } else {
        turnText = 'Computer won';
        turnColor = RoomColors.pink;
      }
    } else if (_turn == 'X') {
      turnText = 'Your turn';
    } else {
      turnText = 'Computer is thinking...';
      turnColor = RoomColors.muted;
    }

    final winLine = finished && _winner != 'draw'
        ? (_isC4
        ? ConnectFourLogic.winningLine(_board)
        : TicTacToeLogic.winningLine(_board)) ??
        const <int>[]
        : const <int>[];

    final enabled = !finished && !_thinking && _turn == 'X';

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: game.title,
                onBack: () => Navigator.of(context).pop(),
                trailing: GameChip(label: 'Vs computer', color: game.color),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  children: [
                    PlayerBar(
                      game: game,
                      left: PlayerSide(
                        name: name.isEmpty ? 'You' : name,
                        note: 'You',
                        symbol: 'X',
                        score: _humanWins,
                      ),
                      right: PlayerSide(
                        name: 'Computer',
                        note: 'Opponent',
                        symbol: 'O',
                        score: _computerWins,
                      ),
                      leftActive: !finished && _turn == 'X',
                      rightActive: !finished && _turn == 'O',
                    ),
                    const SizedBox(height: 14),
                    Text(
                      turnText,
                      style: RoomText.heading(size: 17)
                          .copyWith(color: turnColor),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Center(
                        child: _isC4
                            ? ConnectFourBoardView(
                          board: _board,
                          winLine: winLine,
                          enabled: enabled,
                          onColumnTap: _humanMove,
                        )
                            : TicTacToeBoardView(
                          board: _board,
                          winLine: winLine,
                          enabled: enabled,
                          onTap: _humanMove,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            RoomFooter(
              children: [
                RoomGhostButton(
                  text: 'Restart',
                  icon: Icons.refresh_rounded,
                  onPressed: () => setState(_reset),
                ),
                RoomGhostButton(
                  text: 'Leave',
                  icon: Icons.logout_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}