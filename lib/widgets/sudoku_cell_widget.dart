import 'package:flutter/material.dart';

import '../models/sudoku_cell.dart';
import '../theme/app_theme.dart';

class SudokuCellWidget extends StatelessWidget {
  final SudokuCell cell;
  final bool isSelected;
  final bool isPeerHighlighted;
  final bool isSameNumber;
  final bool isRegionEffectActive;
  final VoidCallback onTap;

  const SudokuCellWidget({
    super.key,
    required this.cell,
    required this.isSelected,
    required this.isPeerHighlighted,
    required this.isSameNumber,
    required this.isRegionEffectActive,
    required this.onTap,
  });

  Color _backgroundColor() {
    if (isRegionEffectActive) return AppColors.effectGlow.withValues(alpha: 0.55);
    if (isSelected) return AppColors.selectedCell;
    if (isSameNumber && cell.value != null) {
      return AppColors.sameNumberHighlight.withValues(alpha: 0.6);
    }
    if (isPeerHighlighted) return AppColors.peerHighlight;
    return AppColors.boardBackground;
  }

  Color _textColor() {
    if (cell.isError) return AppColors.errorText;
    if (cell.isGiven) return AppColors.givenText;
    return AppColors.userText;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        color: _backgroundColor(),
        alignment: Alignment.center,
        child: Text(
          cell.value?.toString() ?? '',
          style: TextStyle(
            fontSize: 22,
            color: _textColor(),
            fontWeight: cell.isGiven ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
