import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_type.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';
import 'lobby_screen.dart';

class CreateGameScreen extends StatefulWidget {
  final GameType gameType;

  const CreateGameScreen({super.key, required this.gameType});

  @override
  State<CreateGameScreen> createState() => _CreateGameScreenState();
}

class _CreateGameScreenState extends State<CreateGameScreen> {
  bool _loading = false;

  Future<void> _create() async {
    final provider = context.read<GameProvider>();
    setState(() => _loading = true);
    try {
      await provider.createGame(widget.gameType);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LobbyScreen()),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Could not create the room. Check your connection and try again.'),
        ),
      );
    }
  }

  Widget _row(Widget icon, String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: RoomColors.border)),
      ),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Text(label, style: RoomText.body(size: 14)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: RoomText.heading(size: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.gameType;
    final name = context.watch<GameProvider>().playerName;

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: 'Create a room',
                subtitle: 'Check the details, then create',
                onBack: _loading ? null : () => Navigator.of(context).pop(),
                trailing: GameChip(label: game.title, color: game.color),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  RoomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _row(
                          _tile(game.icon, game.color),
                          'Game',
                          game.title,
                        ),
                        _row(
                          RoomAvatar(
                            name: name,
                            color: RoomColors.forName(name),
                            size: 28,
                          ),
                          'Host',
                          name.isEmpty ? 'You' : '$name (you)',
                        ),
                        _row(
                          _tile(Icons.groups_rounded, Colors.white),
                          'Players',
                          '2',
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'You get a room code after creating. Share it with your friend.',
                    textAlign: TextAlign.center,
                    style: RoomText.body(size: 12),
                  ),
                ],
              ),
            ),
            RoomFooter(
              children: [
                RoomButton(
                  text: _loading ? 'Creating...' : 'Create room',
                  icon: Icons.add_rounded,
                  onPressed: _loading ? null : _create,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, Color color) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icon, color: color, size: 17),
    );
  }
}