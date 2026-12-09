import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';

class TicTacToeBoard extends StatelessWidget {
  const TicTacToeBoard({
    super.key,
    required this.cells,
    required this.onTap,
    this.enabled = true,
    this.winningLine,
  });

  final List<String> cells;
  final void Function(int index) onTap;
  final bool enabled;
  final List<int>? winningLine;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 9,
        itemBuilder: (context, i) {
          final mark = i < cells.length ? cells[i] : '';
          final canTap = enabled && mark.isEmpty;
          return _Cell(
            mark: mark,
            highlight: winningLine?.contains(i) ?? false,
            onTap: canTap ? () => onTap(i) : null,
          );
        },
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.mark,
    required this.onTap,
    required this.highlight,
  });

  final String mark;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = mark == 'X' ? AppColors.playerX : AppColors.playerO;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: highlight ? color.withValues(alpha: 0.2) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: highlight ? color : AppColors.border),
        ),
        child: Text(
          mark,
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}