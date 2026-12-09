import 'package:flutter/material.dart';

import '../../models/game_room.dart';
import '../../utils/app_theme.dart';
import 'rps_logic.dart';

/// A player's name, points and a row of dots showing progress to 5 points.
class PointsTrack extends StatelessWidget {
  const PointsTrack({
    super.key,
    required this.label,
    required this.points,
    required this.color,
    this.alignEnd = false,
  });

  final String label;
  final int points;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          '$points',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < RpsLogic.winsNeeded; i++)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < points ? color : Colors.transparent,
                  border: Border.all(
                    color: i < points ? color : AppColors.border,
                    width: 1.5,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The three move buttons.
class RpsPicker extends StatelessWidget {
  const RpsPicker({
    super.key,
    required this.onPick,
    required this.enabled,
    this.selected = '',
  });

  final void Function(String move) onPick;
  final bool enabled;
  final String selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final move in RpsLogic.moves)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _MoveButton(
                move: move,
                chosen: selected == move,
                enabled: enabled,
                onTap: () => onPick(move),
              ),
            ),
          ),
      ],
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.move,
    required this.chosen,
    required this.enabled,
    required this.onTap,
  });

  final String move;
  final bool chosen;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled || chosen ? 1 : 0.4,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: chosen ? AppColors.playerX : AppColors.border,
              width: chosen ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(RpsLogic.emoji(move), style: const TextStyle(fontSize: 38)),
              const SizedBox(height: 6),
              Text(
                RpsLogic.label(move),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows both players' picks from the last round and who won it.
class RpsReveal extends StatelessWidget {
  const RpsReveal({
    super.key,
    required this.myPick,
    required this.theirPick,
    required this.theirName,
    required this.text,
    required this.color,
  });

  final String myPick;
  final String theirPick;
  final String theirName;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RevealCard(label: 'You', move: myPick),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('vs', style: TextStyle(color: AppColors.textMuted)),
            ),
            _RevealCard(label: theirName, move: theirPick),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RevealCard extends StatelessWidget {
  const _RevealCard({required this.label, required this.move});

  final String label;
  final String move;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            RpsLogic.emoji(move),
            style: const TextStyle(fontSize: 42),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 90,
          child: Text(
            label,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// The whole play area for an online Rock Paper Scissors match.
class RpsPlayArea extends StatelessWidget {
  const RpsPlayArea({
    super.key,
    required this.room,
    required this.mySymbol,
    required this.opponentName,
    required this.myPendingPick,
    required this.onPick,
  });

  final GameRoom room;
  final String mySymbol;
  final String opponentName;
  final String myPendingPick;
  final void Function(String move) onPick;

  @override
  Widget build(BuildContext context) {
    final iAmHost = mySymbol == 'X';
    final myWins = iAmHost ? room.roundsX : room.roundsO;
    final theirWins = iAmHost ? room.roundsO : room.roundsX;
    final myLast = iAmHost ? room.lastHostPick : room.lastGuestPick;
    final theirLast = iAmHost ? room.lastGuestPick : room.lastHostPick;
    final playing = room.status == 'playing';
    final theirName = opponentName.isEmpty ? 'Opponent' : opponentName;

    String resultText = '';
    Color resultColor = AppColors.textMuted;
    if (room.lastRoundWinner == 'draw') {
      resultText = 'That round was a draw';
    } else if (room.lastRoundWinner == mySymbol) {
      resultText = 'You won that round';
      resultColor = AppColors.win;
    } else if (room.lastRoundWinner.isNotEmpty) {
      resultText = '$theirName won that round';
      resultColor = AppColors.loss;
    }

    final roundShown = playing ? room.rpsRoundNo + 1 : room.rpsRoundNo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Round $roundShown  ·  First to ${RpsLogic.winsNeeded} points',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: PointsTrack(
                label: 'You',
                points: myWins,
                color: AppColors.playerX,
              ),
            ),
            Expanded(
              child: PointsTrack(
                label: theirName,
                points: theirWins,
                color: AppColors.playerO,
                alignEnd: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (room.rpsRoundNo > 0) ...[
          RpsReveal(
            myPick: myLast,
            theirPick: theirLast,
            theirName: theirName,
            text: resultText,
            color: resultColor,
          ),
          const SizedBox(height: 24),
        ],
        RpsPicker(
          enabled: playing && myPendingPick.isEmpty,
          selected: myPendingPick,
          onPick: onPick,
        ),
      ],
    );
  }
}