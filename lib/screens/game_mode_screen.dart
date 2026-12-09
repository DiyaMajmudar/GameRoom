import 'package:flutter/material.dart';

import '../models/game_type.dart';
import '../utils/room_theme.dart';
import '../widgets/choice_card.dart';
import '../widgets/room_kit.dart';
import 'computer_grid_screen.dart';
import 'computer_rps_screen.dart';
import 'multiplayer_screen.dart';

class GameModeScreen extends StatelessWidget {
  final GameType gameType;

  const GameModeScreen({super.key, required this.gameType});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final color = gameType.color;

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: gameType.title,
                subtitle: 'Who do you want to play with?',
                onBack: () => Navigator.of(context).pop(),
                trailing: GameChip(label: 'Play', color: color),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    Expanded(
                      child: ChoiceCard(
                        icon: Icons.groups_rounded,
                        title: 'A friend',
                        subtitle: 'Next: create or join a room',
                        color: color,
                        onTap: () =>
                            _push(context, MultiplayerScreen(gameType: gameType)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ChoiceCard(
                        icon: Icons.smart_toy_rounded,
                        title: 'The computer',
                        subtitle: 'Starts right away',
                        color: color,
                        onTap: () => _push(
                          context,
                          gameType == GameType.rockPaperScissors
                              ? const ComputerRpsScreen()
                              : ComputerGridScreen(gameType: gameType),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 22,
                          height: 6,
                          decoration: BoxDecoration(
                            color: RoomColors.gold,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.white24,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}