import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// A player's symbol (or colour dot) and name.
class PlayerTag extends StatelessWidget {
  const PlayerTag({
    super.key,
    required this.symbol,
    required this.name,
    required this.color,
    this.active = false,
    this.alignEnd = false,
    this.useDot = false,
  });

  final String symbol;
  final String name;
  final Color color;
  final bool active;
  final bool alignEnd;
  final bool useDot;

  @override
  Widget build(BuildContext context) {
    final Widget mark = useDot
        ? Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    )
        : Text(
      symbol,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );

    final nameText = Flexible(
      child: Text(
        name,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 15,
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          color: active ? AppColors.textPrimary : AppColors.textMuted,
        ),
      ),
    );

    return Row(
      mainAxisAlignment:
      alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: alignEnd
          ? [nameText, const SizedBox(width: 8), mark]
          : [mark, const SizedBox(width: 8), nameText],
    );
  }
}

/// The small rounded status label ("Your turn", "Round over", ...).
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// "Score  2 – 1" with the left number in blue and the right in orange.
class ScoreLine extends StatelessWidget {
  const ScoreLine({super.key, required this.left, required this.right});

  final int left;
  final int right;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'Score  ',
        style: const TextStyle(color: AppColors.textMuted),
        children: [
          TextSpan(
            text: '$left',
            style: const TextStyle(
              color: AppColors.playerX,
              fontWeight: FontWeight.w700,
            ),
          ),
          const TextSpan(text: ' – '),
          TextSpan(
            text: '$right',
            style: const TextStyle(
              color: AppColors.playerO,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}