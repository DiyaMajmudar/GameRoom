import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../games/rock_paper_scissors/rps_logic.dart';
import '../models/game_type.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/board_views.dart';
import '../widgets/room_kit.dart';
import 'result_screen.dart';

class ComputerRpsScreen extends StatefulWidget {
  const ComputerRpsScreen({super.key});

  @override
  State<ComputerRpsScreen> createState() => _ComputerRpsScreenState();
}

class _ComputerRpsScreenState extends State<ComputerRpsScreen> {
  final Random _random = Random();

  int _me = 0;
  int _computer = 0;
  int _round = 1;
  String _myLast = '';
  String _computerLast = '';
  String _lastResult = '';
  bool _finished = false;
  bool _resultReady = false;
  String _winner = '';
  int _humanSeries = 0; // matches won over this session
  int _computerSeries = 0;
  int _token = 0;

  void _reset() {
    _token++;
    _me = 0;
    _computer = 0;
    _round = 1;
    _myLast = '';
    _computerLast = '';
    _lastResult = '';
    _finished = false;
    _resultReady = false;
    _winner = '';
  }

  void _pick(String move) {
    if (_finished) return;
    final computerMove = RpsLogic.randomMove(_random);
    final r = RpsLogic.compare(move, computerMove); // 'X' me, 'O' computer

    setState(() {
      _myLast = move;
      _computerLast = computerMove;
      _lastResult = r == 'X'
          ? 'won'
          : r == 'O'
          ? 'lost'
          : 'draw';
      if (r == 'X') _me++;
      if (r == 'O') _computer++;
      _round++;
    });

    if (_me >= RpsLogic.winsNeeded || _computer >= RpsLogic.winsNeeded) {
      _finish(_me >= RpsLogic.winsNeeded ? 'X' : 'O');
    }
  }

  void _finish(String winner) {
    setState(() {
      _finished = true;
      _winner = winner;
      if (winner == 'X') _humanSeries++;
      if (winner == 'O') _computerSeries++;
    });

    // Saves to Firebase and Google Sheets. Never interrupts the game.
    context.read<GameProvider>().saveComputerMatch(
      gameType: GameType.rockPaperScissors,
      winner: winner,
      humanScore: _me,
      computerScore: _computer,
    );

    final token = _token;
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted || token != _token) return;
      setState(() => _resultReady = true);
    });
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    const game = GameType.rockPaperScissors;

    if (_resultReady) {
      return Scaffold(
        body: RoomBackground(
          child: ResultView(
            game: game,
            outcome: _winner == 'X' ? 'won' : 'lost',
            opponentName: 'Computer',
            mode: 'Computer',
            series: '$_me - $_computer',
            primaryLabel: 'Play again',
            onPrimary: () => setState(_reset),
            onHome: _home,
            note: 'Matches won today: $_humanSeries - $_computerSeries',
          ),
        ),
      );
    }

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: game.title,
                subtitle: 'First to ${RpsLogic.winsNeeded} points',
                onBack: () => Navigator.of(context).pop(),
                trailing: GameChip(label: 'Vs computer', color: game.color),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: RpsArea(
                  oppName: 'Computer',
                  myScore: _me,
                  oppScore: _computer,
                  round: _round,
                  myLast: _myLast,
                  oppLast: _computerLast,
                  lastResult: _lastResult,
                  myPending: '',
                  waiting: false,
                  enabled: !_finished,
                  onPick: _pick,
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