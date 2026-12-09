import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/match_result.dart';
import '../providers/game_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/game_art.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.matches,
    this.title = 'Match history',
  });

  final List<MatchResult> matches;
  final String title;

  static String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: matches.isEmpty
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No matches yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Play a game and it shows up here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: matches.length,
          separatorBuilder: (_, _) =>
          const Divider(height: 1, color: AppColors.border),
          itemBuilder: (context, i) {
            final m = matches[i];
            final result = m.resultFor(provider.uid);
            final Color color;
            final String label;
            switch (result) {
              case 'won':
                color = AppColors.win;
                label = 'Won';
              case 'lost':
                color = AppColors.loss;
                label = 'Lost';
              default:
                color = AppColors.textMuted;
                label = 'Draw';
            }

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  GameArt(game: m.gameType, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${provider.playerName} vs '
                              '${m.opponentNameFor(provider.uid)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${m.gameType.title}  ·  '
                              '${_formatDate(m.playedAt)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}