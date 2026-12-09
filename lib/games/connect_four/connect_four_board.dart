import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'connect_four_logic.dart';

class ConnectFourBoard extends StatelessWidget {
  const ConnectFourBoard({
    super.key,
    required this.cells,
    required this.onColumnTap,
    this.enabled = true,
    this.winningLine,
  });

  final List<String> cells;
  final void Function(int column) onColumnTap;
  final bool enabled;
  final List<int>? winningLine;

  @override
  Widget build(BuildContext context) {
    const cols = ConnectFourLogic.columns;
    const rows = ConnectFourLogic.rows;
    final board =
    cells.length == cols * rows ? cells : List<String>.filled(cols * rows, '');
    final win = winningLine ?? const <int>[];

    return AspectRatio(
      aspectRatio: cols / rows,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF1B2A57),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            for (var c = 0; c < cols; c++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? () => onColumnTap(c) : null,
                  child: Column(
                    children: [
                      for (var r = 0; r < rows; r++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: _Disc(
                              mark: board[r * cols + c],
                              highlight: win.contains(r * cols + c),
                            ),
                          ),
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

class _Disc extends StatelessWidget {
  const _Disc({required this.mark, required this.highlight});

  final String mark;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final Color color;
    if (mark == 'X') {
      color = AppColors.playerX;
    } else if (mark == 'O') {
      color = AppColors.playerO;
    } else {
      color = AppColors.background;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: highlight ? Border.all(color: Colors.white, width: 3) : null,
      ),
    );
  }
}