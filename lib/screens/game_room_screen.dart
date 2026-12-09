import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../games/rock_paper_scissors/rps_logic.dart';
import '../models/game_type.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';
import 'enter_name_screen.dart';
import 'game_mode_screen.dart';
import 'how_to_play_screen.dart';
import 'stats_screen.dart';

class GameRoomScreen extends StatefulWidget {
  const GameRoomScreen({super.key});

  @override
  State<GameRoomScreen> createState() => _GameRoomScreenState();
}

class _GameRoomScreenState extends State<GameRoomScreen> {
  GameType _selected = GameType.ticTacToe;

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _tab(GameType game) {
    final selected = game == _selected;
    return Expanded(
      child: Semantics(
        label: game.title,
        button: true,
        child: GestureDetector(
          onTap: () => setState(() => _selected = game),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: selected
                  ? game.color.withValues(alpha: 0.16)
                  : RoomColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? game.color : RoomColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Icon(
              game.icon,
              color: selected ? game.color : RoomColors.muted,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<GameProvider>().playerName;
    final game = _selected;

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            // ---------- Header ----------
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
                child: Row(
                  children: [
                    RoomAvatar(
                      name: name,
                      color: RoomColors.forName(name),
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome back', style: RoomText.body(size: 12)),
                          Text(
                            name.isEmpty ? 'Player' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RoomText.heading(size: 17),
                          ),
                        ],
                      ),
                    ),
                    RoomIconButton(
                      icon: Icons.edit_rounded,
                      onTap: () => _push(const EnterNameScreen()),
                    ),
                  ],
                ),
              ),
            ),

            // ---------- Content ----------
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Row(
                    children: [
                      for (final g in GameType.values) _tab(g),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: RoomCard(
                      key: ValueKey(game),
                      color: game.color.withValues(alpha: 0.07),
                      borderColor: game.color.withValues(alpha: 0.6),
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 26),
                      child: Column(
                        children: [
                          _GamePreview(game: game),
                          const SizedBox(height: 22),
                          Text(game.title, style: RoomText.heading(size: 22)),
                          const SizedBox(height: 6),
                          Text(
                            game.subtitle,
                            style: RoomText.body(size: 13, color: game.color),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            game.goal,
                            textAlign: TextAlign.center,
                            style: RoomText.body(size: 13)
                                .copyWith(height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Footer ----------
            RoomFooter(
              stacked: true,
              children: [
                RoomButton(
                  text: 'Play',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => _push(GameModeScreen(gameType: game)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: RoomGhostButton(
                        text: 'Stats',
                        height: 46,
                        icon: Icons.bar_chart_rounded,
                        onPressed: () => _push(const StatsScreen()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RoomGhostButton(
                        text: 'How to play',
                        height: 46,
                        icon: Icons.help_outline_rounded,
                        onPressed: () =>
                            _push(HowToPlayScreen(initialGame: game)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A small picture of the selected game.
class _GamePreview extends StatelessWidget {
  final GameType game;

  const _GamePreview({required this.game});

  @override
  Widget build(BuildContext context) {
    switch (game) {
      case GameType.ticTacToe:
        return _ticTacToe();
      case GameType.connectFour:
        return _connectFour();
      case GameType.rockPaperScissors:
        return _rps();
    }
  }

  Widget _ticTacToe() {
    const cells = ['X', 'O', '', '', 'X', '', 'O', '', 'X'];
    return SizedBox(
      width: 138,
      child: GridView.count(
        padding: EdgeInsets.zero,
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final c in cells)
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: RoomColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: RoomColors.border),
              ),
              child: Text(
                c,
                style: RoomText.title(size: 24).copyWith(
                  color: c == 'X' ? RoomColors.teal : Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _connectFour() {
    final cells = List<String>.filled(42, '');
    void put(int row, int col, String who) => cells[row * 7 + col] = who;
    put(5, 1, 'X');
    put(5, 2, 'X');
    put(5, 3, 'O');
    put(5, 4, 'X');
    put(4, 2, 'O');
    put(4, 3, 'X');
    put(4, 4, 'O');
    put(3, 3, 'O');

    return Container(
      width: 210,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: RoomColors.purple.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RoomColors.border),
      ),
      child: GridView.count(
        padding: EdgeInsets.zero,
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        children: [
          for (final c in cells)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c == 'X'
                    ? RoomColors.pink
                    : c == 'O'
                    ? RoomColors.gold
                    : RoomColors.background,
              ),
            ),
        ],
      ),
    );
  }

  Widget _rps() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < RpsLogic.moves.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: RoomColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RoomColors.border),
            ),
            child: Text(
              RpsLogic.emoji(RpsLogic.moves[i]),
              style: const TextStyle(fontSize: 30),
            ),
          ),
        ],
      ],
    );
  }
}