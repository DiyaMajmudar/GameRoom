import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';
import 'online_game_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  bool _handled = false; // so we only leave this page once
  bool _seenRoom = false;

  void _goToGame() {
    if (_handled) return;
    _handled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnlineGameScreen()),
      );
    });
  }

  void _goHome() {
    if (_handled) return;
    _handled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  Future<void> _leave() async {
    if (_handled) return;
    _handled = true;
    await context.read<GameProvider>().leave();
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Code copied'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Widget _seat({
    required Widget leading,
    required String name,
    required String note,
    Widget? trailing,
    bool waiting = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: waiting ? Colors.transparent : RoomColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: waiting ? Colors.white12 : RoomColors.border,
        ),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: RoomText.heading(size: 15)),
                Text(note, style: RoomText.body(size: 12)),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final room = game.room;

    if (room != null) {
      _seenRoom = true;
      if (room.status != 'waiting') _goToGame();
    } else if (_seenRoom) {
      _goHome(); // the room was closed
    }

    final code = room?.code ?? game.roomCode ?? '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        body: RoomBackground(
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: RoomHeader(
                  title: 'Lobby',
                  subtitle: 'Waiting for your friend',
                  onBack: _leave,
                  trailing: room == null
                      ? null
                      : GameChip(
                    label: room.gameType.title,
                    color: room.gameType.color,
                  ),
                ),
              ),
              Expanded(
                child: room == null
                    ? const Center(
                  child: CircularProgressIndicator(color: RoomColors.gold),
                )
                    : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  children: [
                    RoomCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 20),
                      child: Column(
                        children: [
                          Text('Room code', style: RoomText.body(size: 13)),
                          const SizedBox(height: 6),
                          Text(
                            code,
                            style: RoomText.title(size: 38)
                                .copyWith(letterSpacing: 6),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: 150,
                            child: RoomGhostButton(
                              text: 'Copy code',
                              height: 42,
                              icon: Icons.copy_rounded,
                              onPressed: () => _copy(code),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Send this code to your friend.',
                            style: RoomText.body(size: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text('Players', style: RoomText.body(size: 13)),
                    ),
                    _seat(
                      leading: RoomAvatar(
                        name: room.hostName,
                        color: RoomColors.forName(room.hostName),
                        size: 38,
                      ),
                      name: room.hostName,
                      note: 'Host',
                      trailing: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: RoomColors.teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    if (room.hasGuest)
                      _seat(
                        leading: RoomAvatar(
                          name: room.guestName,
                          color: RoomColors.forName(room.guestName),
                          size: 38,
                        ),
                        name: room.guestName,
                        note: 'Joined',
                        trailing: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: RoomColors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    else
                      _seat(
                        waiting: true,
                        leading: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: RoomColors.gold,
                              ),
                            ),
                          ),
                        ),
                        name: 'Waiting for a friend...',
                        note: 'The game starts when they join',
                      ),
                  ],
                ),
              ),
              RoomFooter(
                children: [
                  RoomGhostButton(
                    text: 'Leave room',
                    icon: Icons.logout_rounded,
                    onPressed: _leave,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}