import 'package:flutter/material.dart';

import '../models/game_type.dart';
import '../utils/room_theme.dart';
import '../widgets/choice_card.dart';
import '../widgets/room_kit.dart';
import 'create_game_screen.dart';
import 'join_game_screen.dart';

class MultiplayerScreen extends StatelessWidget {
  final GameType gameType;

  const MultiplayerScreen({super.key, required this.gameType});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 22,
          height: 6,
          decoration: BoxDecoration(
            color: RoomColors.gold,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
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
                title: 'With a friend',
                subtitle: 'What do you want to do?',
                onBack: () => Navigator.of(context).pop(),
                trailing: GameChip(label: gameType.title, color: color),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    Expanded(
                      child: ChoiceCard(
                        icon: Icons.add_rounded,
                        title: 'Create a room',
                        subtitle: 'Get a code and share it',
                        color: color,
                        onTap: () => _push(
                            context, CreateGameScreen(gameType: gameType)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ChoiceCard(
                        icon: Icons.vpn_key_rounded,
                        title: 'Join a room',
                        subtitle: "Enter your friend's code",
                        color: color,
                        onTap: () => _push(context, const JoinGameScreen()),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _dots(),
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