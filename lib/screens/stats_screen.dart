import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_type.dart';
import '../models/match_result.dart';
import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<List<MatchResult>> _future;
  GameType? _filter; // null means all games

  @override
  void initState() {
    super.initState();
    _future = context.read<GameProvider>().loadMatches();
  }

  void _retry() {
    setState(() => _future = context.read<GameProvider>().loadMatches());
  }

  static String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Widget _tab({
    required String semantic,
    required Widget child,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Semantics(
        label: semantic,
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 46,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.16) : RoomColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? color : RoomColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    return Row(
      children: [
        _tab(
          semantic: 'All games',
          selected: _filter == null,
          color: RoomColors.gold,
          onTap: () => setState(() => _filter = null),
          child: Text(
            'All',
            style: RoomText.heading(size: 14).copyWith(
              color: _filter == null ? RoomColors.gold : RoomColors.muted,
            ),
          ),
        ),
        for (final g in GameType.values)
          _tab(
            semantic: g.title,
            selected: _filter == g,
            color: g.color,
            onTap: () => setState(() => _filter = g),
            child: Icon(
              g.icon,
              size: 22,
              color: _filter == g ? g.color : RoomColors.muted,
            ),
          ),
      ],
    );
  }

  Widget _highlight(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: RoomText.body(size: 12)),
          const SizedBox(height: 4),
          Text(value, style: RoomText.title(size: 30).copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _count(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: RoomColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RoomColors.border),
        ),
        child: Column(
          children: [
            Text('$value',
                style: RoomText.heading(size: 22).copyWith(color: color)),
            Text(label, style: RoomText.body(size: 12)),
          ],
        ),
      ),
    );
  }

  Widget _recentRow(MatchResult m, String uid, {required bool last}) {
    final result = m.resultFor(uid);
    final Color color;
    final String label;
    if (result == 'won') {
      color = RoomColors.teal;
      label = 'Win';
    } else if (result == 'lost') {
      color = RoomColors.pink;
      label = 'Loss';
    } else {
      color = RoomColors.muted;
      label = 'Draw';
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: RoomColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: m.gameType.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(m.gameType.icon, color: m.gameType.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'vs ${m.opponentNameFor(uid)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RoomText.heading(size: 14),
                ),
                Text(
                  '${m.gameType.title}  |  ${_dayLabel(m.playedAt)}',
                  style: RoomText.body(size: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: RoomText.heading(size: 12).copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(List<MatchResult> all) {
    final provider = context.read<GameProvider>();
    final uid = provider.uid;
    final myName = provider.playerName.trim().toLowerCase();

    // Only matches played under the current name. The phone's hidden ID is
    // shared by every name used on this phone, so the name decides whose
    // matches are shown.
    final mine = all.where((m) {
      final nameInMatch =
      (uid == m.playerXId ? m.playerXName : m.playerOName)
          .trim()
          .toLowerCase();
      return nameInMatch == myName;
    }).toList();

    final list = _filter == null
        ? mine
        : mine.where((m) => m.gameType == _filter).toList();

    var wins = 0, losses = 0, draws = 0;
    for (final m in list) {
      final r = m.resultFor(uid);
      if (r == 'won') {
        wins++;
      } else if (r == 'lost') {
        losses++;
      } else {
        draws++;
      }
    }
    final played = list.length;
    final winRate = played == 0 ? 0 : (wins * 100 / played).round();
    final recent = list.take(8).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _tabs(),
        const SizedBox(height: 16),
        RoomCard(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            children: [
              _highlight('Played', '$played', Colors.white),
              Container(width: 1, height: 44, color: RoomColors.border),
              _highlight('Win rate', '$winRate%', RoomColors.teal),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _count('Wins', wins, RoomColors.teal),
            const SizedBox(width: 10),
            _count('Losses', losses, RoomColors.pink),
            const SizedBox(width: 10),
            _count('Draws', draws, RoomColors.blue),
          ],
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('Recent matches', style: RoomText.body(size: 13)),
        ),
        RoomCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: recent.isEmpty
              ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No matches yet. Play a game and it shows up here.',
                textAlign: TextAlign.center,
                style: RoomText.body(size: 13),
              ),
            ),
          )
              : Column(
            children: [
              for (var i = 0; i < recent.length; i++)
                _recentRow(recent[i], uid, last: i == recent.length - 1),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<GameProvider>().playerName;

    return Scaffold(
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: 'Stats',
                subtitle: name.isEmpty ? 'Your matches' : 'Matches played as $name',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<MatchResult>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(color: RoomColors.gold),
                    );
                  }
                  if (snap.hasError) {
                    return CenteredScroll(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_rounded,
                              size: 48, color: RoomColors.pink),
                          const SizedBox(height: 12),
                          Text("Couldn't load your stats",
                              style: RoomText.heading(size: 18)),
                          const SizedBox(height: 4),
                          Text('Check your connection and try again.',
                              style: RoomText.body(size: 13)),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 160,
                            child: RoomGhostButton(
                              text: 'Try again',
                              height: 44,
                              icon: Icons.refresh_rounded,
                              onPressed: _retry,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return _content(snap.data ?? const <MatchResult>[]);
                },
              ),
            ),
            RoomFooter(
              children: [
                RoomButton(
                  text: 'Play now',
                  icon: Icons.play_arrow_rounded,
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