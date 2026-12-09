import 'package:flutter/material.dart';

import '../models/game_type.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';

/// The Result page. It is shown inside the game screens when a match ends.
/// [outcome] is 'won', 'lost' or 'draw'.
class ResultView extends StatelessWidget {
  final GameType game;
  final String outcome;
  final String opponentName;
  final String mode; // 'Online' or 'Computer'
  final String? series; // for example '2 - 1'
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback onHome;
  final String? note;

  const ResultView({
    super.key,
    required this.game,
    required this.outcome,
    required this.opponentName,
    required this.mode,
    required this.primaryLabel,
    required this.onPrimary,
    required this.onHome,
    this.series,
    this.note,
  });

  Color get _color {
    if (outcome == 'won') return RoomColors.gold;
    if (outcome == 'lost') return RoomColors.pink;
    return RoomColors.blue;
  }

  IconData get _icon {
    if (outcome == 'won') return Icons.emoji_events_rounded;
    if (outcome == 'lost') return Icons.sentiment_dissatisfied_rounded;
    return Icons.handshake_rounded;
  }

  String get _title {
    if (outcome == 'won') return 'You won!';
    if (outcome == 'lost') return 'You lost';
    return "It's a draw";
  }

  String get _resultWord {
    if (outcome == 'won') return 'Win';
    if (outcome == 'lost') return 'Loss';
    return 'Draw';
  }

  Widget _row(String label, String value, {Color? color, bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: RoomColors.border)),
      ),
      child: Row(
        children: [
          Text(label, style: RoomText.body(size: 14)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: RoomText.heading(size: 14)
                  .copyWith(color: color ?? Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      _row('Game', game.title),
      _row('Opponent', opponentName),
      _row('Mode', mode),
      if (series != null) _row('Score', series!),
      _row('Result', _resultWord, color: _color, last: true),
    ];

    return Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: CenteredScroll(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _color.withValues(alpha: 0.16),
                    ),
                    child: Icon(_icon, size: 52, color: _color),
                  ),
                  const SizedBox(height: 16),
                  Text(_title, style: RoomText.title(size: 30)),
                  const SizedBox(height: 4),
                  Text(
                    '${game.title} vs $opponentName',
                    style: RoomText.body(size: 14),
                  ),
                  const SizedBox(height: 22),
                  RoomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(children: rows),
                  ),
                  if (note != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      note!,
                      textAlign: TextAlign.center,
                      style: RoomText.body(size: 13, color: game.color),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        RoomFooter(
          children: [
            RoomGhostButton(
              text: 'Home',
              icon: Icons.home_rounded,
              onPressed: onHome,
            ),
            RoomButton(
              text: primaryLabel,
              icon: Icons.refresh_rounded,
              onPressed: onPrimary,
            ),
          ],
        ),
      ],
    );
  }
}