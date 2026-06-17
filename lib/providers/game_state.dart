import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logic/sudoku_generator.dart';
import '../models/difficulty.dart';
import '../models/region_effect.dart';
import '../models/sudoku_cell.dart';

(List<List<int>>, List<List<int>>) _generatePuzzle(int clueCount) =>
    SudokuGenerator.generate(clueCount);

class GameState extends ChangeNotifier {
  static const int maxMistakes = 3;

  Difficulty difficulty = Difficulty.medium;
  List<List<SudokuCell>> grid = List.generate(
    9,
    (r) => List.generate(
      9,
      (c) => SudokuCell(row: r, col: c, solution: 1, isGiven: false),
    ),
  );

  bool isLoading = true;
  bool isGameOver = false;
  bool isCompleted = false;
  bool isPaused = false;

  int mistakes = 0;
  int? selectedRow;
  int? selectedCol;
  int? highlightNumber;

  Duration elapsed = Duration.zero;
  Timer? _ticker;

  final Set<int> completedRows = {};
  final Set<int> completedCols = {};
  final Set<int> completedBlocks = {};
  final List<RegionEffect> activeEffects = [];
  int _effectIdCounter = 0;

  String get formattedTime {
    final totalSeconds = elapsed.inSeconds;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> startNewGame(Difficulty newDifficulty) async {
    _stopTimer();
    difficulty = newDifficulty;
    isLoading = true;
    selectedRow = null;
    selectedCol = null;
    highlightNumber = null;
    mistakes = 0;
    isGameOver = false;
    isCompleted = false;
    isPaused = false;
    elapsed = Duration.zero;
    completedRows.clear();
    completedCols.clear();
    completedBlocks.clear();
    activeEffects.clear();
    notifyListeners();

    final (puzzle, solution) =
        await compute(_generatePuzzle, newDifficulty.clueCount);

    grid = List.generate(
      9,
      (r) => List.generate(9, (c) {
        final given = puzzle[r][c];
        return SudokuCell(
          row: r,
          col: c,
          solution: solution[r][c],
          isGiven: given != 0,
          value: given != 0 ? given : null,
        );
      }),
    );

    isLoading = false;
    _startTimer();
    notifyListeners();
  }

  Future<void> restart() => startNewGame(difficulty);

  void selectCell(int row, int col) {
    if (isLoading || isGameOver || isCompleted || isPaused) return;
    selectedRow = row;
    selectedCol = col;
    highlightNumber = grid[row][col].value;
    notifyListeners();
  }

  void inputNumber(int number) {
    if (isLoading || isGameOver || isCompleted || isPaused) return;
    final row = selectedRow;
    final col = selectedCol;
    if (row == null || col == null) {
      highlightNumber = number;
      notifyListeners();
      return;
    }

    final cell = grid[row][col];
    if (cell.isGiven) {
      highlightNumber = number;
      notifyListeners();
      return;
    }

    if (cell.value == number) {
      cell.value = null;
      cell.isError = false;
      highlightNumber = null;
    } else {
      cell.value = number;
      cell.isError = number != cell.solution;
      if (cell.isError) {
        mistakes++;
      }
      highlightNumber = number;
    }

    _checkRegionCompletion(row, col, cell.blockIndex);

    if (mistakes >= maxMistakes) {
      isGameOver = true;
      _stopTimer();
    } else if (_isBoardSolved()) {
      isCompleted = true;
      _stopTimer();
    }

    notifyListeners();
  }

  void togglePause() {
    if (isLoading || isGameOver || isCompleted) return;
    isPaused = !isPaused;
    if (isPaused) {
      _stopTimer();
    } else {
      _startTimer();
    }
    notifyListeners();
  }

  int correctCountFor(int number) {
    var count = 0;
    for (final row in grid) {
      for (final cell in row) {
        if (cell.value == number && cell.isCorrect) count++;
      }
    }
    return count;
  }

  bool _isBoardSolved() {
    for (final row in grid) {
      for (final cell in row) {
        if (!cell.isCorrect) return false;
      }
    }
    return true;
  }

  bool _isRowComplete(int row) => grid[row].every((cell) => cell.isCorrect);

  bool _isColComplete(int col) =>
      grid.every((row) => row[col].isCorrect);

  bool _isBlockComplete(int block) {
    final blockRow = (block ~/ 3) * 3;
    final blockCol = (block % 3) * 3;
    for (var r = blockRow; r < blockRow + 3; r++) {
      for (var c = blockCol; c < blockCol + 3; c++) {
        if (!grid[r][c].isCorrect) return false;
      }
    }
    return true;
  }

  void _checkRegionCompletion(int row, int col, int block) {
    _checkRegion(RegionType.row, row, _isRowComplete(row), completedRows);
    _checkRegion(
        RegionType.column, col, _isColComplete(col), completedCols);
    _checkRegion(
        RegionType.block, block, _isBlockComplete(block), completedBlocks);
  }

  void _checkRegion(
      RegionType type, int index, bool isComplete, Set<int> completedSet) {
    if (isComplete && !completedSet.contains(index)) {
      completedSet.add(index);
      _fireEffect(type, index);
    } else if (!isComplete && completedSet.contains(index)) {
      completedSet.remove(index);
    }
  }

  void _fireEffect(RegionType type, int index) {
    final effect =
        RegionEffect(type: type, index: index, id: _effectIdCounter++);
    activeEffects.add(effect);
    Future.delayed(const Duration(milliseconds: 900), () {
      activeEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  void _startTimer() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
  }

  void _stopTimer() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
