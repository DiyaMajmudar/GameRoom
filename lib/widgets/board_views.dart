import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../games/rock_paper_scissors/rps_logic.dart';
import '../models/game_type.dart';
import '../utils/room_theme.dart';

/// Colour of a mark ('X' or 'O') in a game.
Color markColor(GameType game, String symbol) {
  if (game == GameType.connectFour) {
    return symbol == 'X' ? RoomColors.pink : RoomColors.gold;
  }
  return symbol == 'X' ? RoomColors.teal : Colors.white;
}

class PlayerSide {
  final String name;
  final String note; // 'You', 'Friend', 'Opponent'
  final String symbol; // 'X' or 'O'
  final int score;

  const PlayerSide({
    required this.name,
    required this.note,
    required this.symbol,
    this.score = 0,
  });
}

/// Two player cards side by side. The player whose turn it is is highlighted.
class PlayerBar extends StatelessWidget {
  final GameType game;
  final PlayerSide left;
  final PlayerSide right;
  final bool leftActive;
  final bool rightActive;

  const PlayerBar({
    super.key,
    required this.game,
    required this.left,
    required this.right,
    this.leftActive = false,
    this.rightActive = false,
  });

  Widget _mark(PlayerSide s) {
    if (game == GameType.connectFour) {
      return Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: markColor(game, s.symbol),
        ),
      );
    }
    return Text(
      s.symbol,
      style: RoomText.title(size: 22)
          .copyWith(color: markColor(game, s.symbol)),
    );
  }

  Widget _card(PlayerSide s, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: active ? game.color.withValues(alpha: 0.10) : RoomColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? game.color : RoomColors.border,
          width: active ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 24, child: Center(child: _mark(s))),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RoomText.heading(size: 13),
                ),
                Text(s.note, style: RoomText.body(size: 11)),
              ],
            ),
          ),
          Text('${s.score}', style: RoomText.heading(size: 20)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _card(left, leftActive)),
        const SizedBox(width: 10),
        Expanded(child: _card(right, rightActive)),
      ],
    );
  }
}

/// 3 x 3 Tic-Tac-Toe board.
class TicTacToeBoardView extends StatelessWidget {
  final List<String> board;
  final List<int> winLine;
  final bool enabled;
  final ValueChanged<int> onTap;

  const TicTacToeBoardView({
    super.key,
    required this.board,
    required this.enabled,
    required this.onTap,
    this.winLine = const [],
  });

  Widget _cell(int i) {
    final value = i < board.length ? board[i] : '';
    final win = winLine.contains(i);
    return GestureDetector(
      onTap: (enabled && value.isEmpty) ? () => onTap(i) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: win
              ? RoomColors.teal.withValues(alpha: 0.18)
              : RoomColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: win ? RoomColors.teal : RoomColors.border,
            width: win ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: FittedBox(
            child: Text(
              value,
              style: RoomText.title(size: 48)
                  .copyWith(color: markColor(GameType.ticTacToe, value)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.max(
          150.0,
          math.min(math.min(c.maxWidth, c.maxHeight), 340.0),
        );
        return SizedBox(
          width: size,
          height: size,
          child: GridView.count(
            // Without this, Flutter adds the phone's status bar height as
            // padding and the last row gets cut off.
            padding: EdgeInsets.zero,
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (var i = 0; i < 9; i++) _cell(i)],
          ),
        );
      },
    );
  }
}

/// 7 columns x 6 rows Connect Four board. Tapping a column drops a disc.
class ConnectFourBoardView extends StatelessWidget {
  final List<String> board;
  final List<int> winLine;
  final bool enabled;
  final ValueChanged<int> onColumnTap;

  const ConnectFourBoardView({
    super.key,
    required this.board,
    required this.enabled,
    required this.onColumnTap,
    this.winLine = const [],
  });

  static const double _pad = 10;
  static const double _gap = 6;

  Widget _cell(int i) {
    final value = i < board.length ? board[i] : '';
    final win = winLine.contains(i);
    final col = i % 7;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => onColumnTap(col) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: value.isEmpty
              ? RoomColors.background
              : markColor(GameType.connectFour, value),
          border: win ? Border.all(color: Colors.white, width: 3) : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Height of the panel = 6 * cell + 5 * gap + 2 * pad, where
        // cell = (width - 2 * pad - 6 * gap) / 7.
        final byHeight = (c.maxHeight - 2 * _pad - 5 * _gap) * 7 / 6 +
            2 * _pad +
            6 * _gap;
        final width =
        math.max(200.0, math.min(math.min(c.maxWidth, 380.0), byHeight));
        return Container(
          width: width,
          padding: const EdgeInsets.all(_pad),
          decoration: BoxDecoration(
            color: RoomColors.purple.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: RoomColors.border),
          ),
          child: GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 7,
            shrinkWrap: true,
            mainAxisSpacing: _gap,
            crossAxisSpacing: _gap,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (var i = 0; i < 42; i++) _cell(i)],
          ),
        );
      },
    );
  }
}

/// The Rock Paper Scissors play area: scores, the reveal and three buttons.
class RpsArea extends StatelessWidget {
  final String oppName;
  final int myScore;
  final int oppScore;
  final int round;
  final String myLast; // last round's moves ('' if none yet)
  final String oppLast;
  final String lastResult; // 'won', 'lost', 'draw' or ''
  final String myPending; // my pick waiting for the other player
  final bool waiting;
  final bool enabled;
  final ValueChanged<String> onPick;

  const RpsArea({
    super.key,
    required this.oppName,
    required this.myScore,
    required this.oppScore,
    required this.round,
    required this.myLast,
    required this.oppLast,
    required this.lastResult,
    required this.myPending,
    required this.waiting,
    required this.enabled,
    required this.onPick,
  });

  Widget _scoreCard(String label, int score) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: RoomColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RoomColors.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RoomText.body(size: 12),
            ),
            Text('$score', style: RoomText.heading(size: 24)),
          ],
        ),
      ),
    );
  }

  Widget _tile(String move, Color? borderColor) {
    return Container(
      width: 92,
      height: 92,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: RoomColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? RoomColors.border,
          width: borderColor == null ? 1 : 2.5,
        ),
      ),
      child: move.isEmpty
          ? Text('?', style: RoomText.title(size: 38))
          : Text(RpsLogic.emoji(move), style: const TextStyle(fontSize: 44)),
    );
  }

  Widget _moveButton(String move) {
    final selected = myPending == move;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: GestureDetector(
          onTap: enabled ? () => onPick(move) : null,
          child: Opacity(
            opacity: (enabled || selected) ? 1 : 0.45,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: selected
                    ? RoomColors.blue.withValues(alpha: 0.16)
                    : RoomColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? RoomColors.blue : RoomColors.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Text(RpsLogic.emoji(move),
                      style: const TextStyle(fontSize: 32)),
                  const SizedBox(height: 4),
                  Text(RpsLogic.label(move), style: RoomText.body(size: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String left = '';
    String right = '';
    String label = 'Choose your move';
    Color labelColor = RoomColors.blue;
    Color? leftBorder;
    Color? rightBorder;
    String caption = '';

    if (waiting) {
      left = myPending;
      label = 'Waiting for $oppName...';
      labelColor = RoomColors.muted;
    } else if (lastResult.isNotEmpty) {
      left = myLast;
      right = oppLast;
      caption = 'Last round';
      if (lastResult == 'won') {
        label = 'You won the round!';
        labelColor = RoomColors.teal;
        leftBorder = RoomColors.teal;
        rightBorder = RoomColors.pink;
      } else if (lastResult == 'lost') {
        label = '$oppName won the round';
        labelColor = RoomColors.pink;
        leftBorder = RoomColors.pink;
        rightBorder = RoomColors.teal;
      } else {
        label = 'Draw. Go again!';
        labelColor = RoomColors.muted;
      }
    }

    return Column(
      children: [
        Row(
          children: [
            _scoreCard('You', myScore),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Round $round', style: RoomText.body(size: 12)),
            ),
            _scoreCard(oppName, oppScore),
          ],
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 18,
                    child: Text(caption, style: RoomText.body(size: 12)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _tile(left, leftBorder),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text('VS', style: RoomText.body(size: 13)),
                      ),
                      _tile(right, rightBorder),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: RoomText.heading(size: 16)
                        .copyWith(color: labelColor),
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(children: [for (final m in RpsLogic.moves) _moveButton(m)]),
      ],
    );
  }
}