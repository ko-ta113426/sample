import 'dart:math';

/// Generates Sudoku puzzles with a guaranteed unique solution.
class SudokuGenerator {
  static final Random _rng = Random();

  /// Returns (puzzle, solution) 9x9 grids. Empty puzzle cells are 0.
  static (List<List<int>>, List<List<int>>) generate(int clueCount) {
    final solution = _generateSolvedGrid();
    final puzzle = _removeCells(solution, clueCount);
    return (puzzle, solution);
  }

  static List<List<int>> _generateSolvedGrid() {
    final grid = List.generate(9, (_) => List.filled(9, 0));
    _fillGrid(grid);
    return grid;
  }

  static bool _fillGrid(List<List<int>> grid) {
    final pos = _findEmpty(grid);
    if (pos == null) return true;
    final row = pos[0];
    final col = pos[1];
    final candidates = List.generate(9, (i) => i + 1)..shuffle(_rng);
    for (final num in candidates) {
      if (_isValidPlacement(grid, row, col, num)) {
        grid[row][col] = num;
        if (_fillGrid(grid)) return true;
        grid[row][col] = 0;
      }
    }
    return false;
  }

  static List<int>? _findEmpty(List<List<int>> grid) {
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        if (grid[r][c] == 0) return [r, c];
      }
    }
    return null;
  }

  static bool _isValidPlacement(
      List<List<int>> grid, int row, int col, int num) {
    for (var i = 0; i < 9; i++) {
      if (grid[row][i] == num || grid[i][col] == num) return false;
    }
    final blockRow = (row ~/ 3) * 3;
    final blockCol = (col ~/ 3) * 3;
    for (var r = blockRow; r < blockRow + 3; r++) {
      for (var c = blockCol; c < blockCol + 3; c++) {
        if (grid[r][c] == num) return false;
      }
    }
    return true;
  }

  /// Removes cells one at a time (in random order), keeping each removal
  /// only if the puzzle still has exactly one solution.
  static List<List<int>> _removeCells(
      List<List<int>> solution, int clueCount) {
    final puzzle = solution.map((row) => List<int>.from(row)).toList();
    final positions = [
      for (var r = 0; r < 9; r++)
        for (var c = 0; c < 9; c++) [r, c]
    ]..shuffle(_rng);

    var removed = 0;
    final targetRemoved = 81 - clueCount;

    for (final pos in positions) {
      if (removed >= targetRemoved) break;
      final r = pos[0];
      final c = pos[1];
      final backup = puzzle[r][c];
      puzzle[r][c] = 0;
      if (_countSolutions(puzzle, 2) == 1) {
        removed++;
      } else {
        puzzle[r][c] = backup;
      }
    }
    return puzzle;
  }

  static int _countSolutions(List<List<int>> grid, int limit) {
    final copy = grid.map((row) => List<int>.from(row)).toList();
    var count = 0;

    bool search() {
      final pos = _findEmpty(copy);
      if (pos == null) {
        count++;
        return count >= limit;
      }
      final row = pos[0];
      final col = pos[1];
      for (var num = 1; num <= 9; num++) {
        if (_isValidPlacement(copy, row, col, num)) {
          copy[row][col] = num;
          if (search()) return true;
          copy[row][col] = 0;
        }
      }
      return false;
    }

    search();
    return count;
  }
}
