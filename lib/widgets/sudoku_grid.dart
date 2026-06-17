import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/region_effect.dart';
import '../providers/game_state.dart';
import '../theme/app_theme.dart';
import 'sudoku_cell_widget.dart';

class SudokuGrid extends StatelessWidget {
  const SudokuGrid({super.key});

  Border _borderFor(int row, int col) {
    const thick = BorderSide(color: AppColors.blockBorder, width: 2.2);
    const thin = BorderSide(color: AppColors.gridLine, width: 0.6);

    return Border(
      top: row == 0 ? thick : thin,
      left: col == 0 ? thick : thin,
      right: (col == 8 || (col + 1) % 3 == 0) ? thick : thin,
      bottom: (row == 8 || (row + 1) % 3 == 0) ? thick : thin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        final effectRows =
            game.activeEffects.where((e) => e.type == RegionType.row).map((e) => e.index).toSet();
        final effectCols = game.activeEffects
            .where((e) => e.type == RegionType.column)
            .map((e) => e.index)
            .toSet();
        final effectBlocks = game.activeEffects
            .where((e) => e.type == RegionType.block)
            .map((e) => e.index)
            .toSet();

        final selRow = game.selectedRow;
        final selCol = game.selectedCol;
        final selBlock =
            (selRow != null && selCol != null) ? game.grid[selRow][selCol].blockIndex : null;

        return AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.blockBorder, width: 2.5),
              color: AppColors.boardBackground,
            ),
            child: Column(
              children: List.generate(9, (row) {
                return Expanded(
                  child: Row(
                    children: List.generate(9, (col) {
                      final cell = game.grid[row][col];
                      final isSelected = selRow == row && selCol == col;
                      final isPeer = !isSelected &&
                          (selRow == row ||
                              selCol == col ||
                              (selBlock != null && cell.blockIndex == selBlock));
                      final isSameNumber =
                          game.highlightNumber != null && cell.value == game.highlightNumber;
                      final isEffectActive = effectRows.contains(row) ||
                          effectCols.contains(col) ||
                          effectBlocks.contains(cell.blockIndex);

                      return Expanded(
                        child: Container(
                          decoration: BoxDecoration(border: _borderFor(row, col)),
                          child: SudokuCellWidget(
                            cell: cell,
                            isSelected: isSelected,
                            isPeerHighlighted: isPeer,
                            isSameNumber: isSameNumber,
                            isRegionEffectActive: isEffectActive,
                            onTap: () => game.selectCell(row, col),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
