import 'package:flutter/material.dart';

import '../models/game_type.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';

class HowToPlayScreen extends StatefulWidget {
  final GameType initialGame;

  const HowToPlayScreen({super.key, this.initialGame = GameType.ticTacToe});

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen> {
  late GameType _game;

  @override
  void initState() {
    super.initState();
    _game = widget.initialGame;
  }

  Widget _tab(GameType g) {
    final selected = g == _game;
    return Expanded(
      child: Semantics(
        label: g.title,
        button: true,
        child: GestureDetector(
          onTap: () => setState(() => _game = g),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: selected ? g.color.withValues(alpha: 0.16) : RoomColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? g.color : RoomColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Icon(
              g.icon,
              color: selected ? g.color : RoomColors.muted,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    final rules = game.rules;

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: 'How to play',
                subtitle: 'Rules for each game',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Row(children: [for (final g in GameType.values) _tab(g)]),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.title, style: RoomText.heading(size: 22)),
                        const SizedBox(height: 4),
                        Text(
                          game.goal,
                          style: RoomText.body(size: 13, color: game.color)
                              .copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < rules.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RoomCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: game.color,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: RoomText.heading(size: 13)
                                    .copyWith(color: RoomColors.onGold),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                rules[i],
                                style: RoomText.body(size: 14, color: Colors.white)
                                    .copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            RoomFooter(
              children: [
                RoomButton(
                  text: 'Got it',
                  icon: Icons.check_rounded,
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