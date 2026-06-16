import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_app/logic/sudoku_generator.dart';
import 'package:sudoku_app/models/region_effect.dart';
import 'package:sudoku_app/models/sudoku_cell.dart';
import 'package:sudoku_app/providers/game_state.dart';

GameState _gameWithPuzzle(int clueCount) {
  final (puzzle, solution) = SudokuGenerator.generate(clueCount);
  final game = GameState();
  game.grid = List.generate(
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
  game.isLoading = false;
  return game;
}

int? _firstEmptyEditableCell(GameState game) {
  for (var r = 0; r < 9; r++) {
    for (var c = 0; c < 9; c++) {
      if (!game.grid[r][c].isGiven) return r * 9 + c;
    }
  }
  return null;
}

void main() {
  test('entering a wrong number marks the cell as an error and counts a mistake', () {
    final game = _gameWithPuzzle(40);
    final idx = _firstEmptyEditableCell(game)!;
    final r = idx ~/ 9, c = idx % 9;
    final correct = game.grid[r][c].solution;
    final wrong = correct == 9 ? 1 : correct + 1;

    game.selectCell(r, c);
    game.inputNumber(wrong);

    expect(game.grid[r][c].isError, isTrue);
    expect(game.grid[r][c].value, wrong);
    expect(game.mistakes, 1);
  });

  test('entering the correct number clears any prior error', () {
    final game = _gameWithPuzzle(40);
    final idx = _firstEmptyEditableCell(game)!;
    final r = idx ~/ 9, c = idx % 9;
    final correct = game.grid[r][c].solution;
    final wrong = correct == 9 ? 1 : correct + 1;

    game.selectCell(r, c);
    game.inputNumber(wrong);
    game.inputNumber(correct);

    expect(game.grid[r][c].isError, isFalse);
    expect(game.grid[r][c].value, correct);
  });

  test('tapping the same number again erases the cell', () {
    final game = _gameWithPuzzle(40);
    final idx = _firstEmptyEditableCell(game)!;
    final r = idx ~/ 9, c = idx % 9;
    final correct = game.grid[r][c].solution;

    game.selectCell(r, c);
    game.inputNumber(correct);
    game.inputNumber(correct);

    expect(game.grid[r][c].value, isNull);
  });

  test('selecting a filled cell highlights its number for peer matching', () {
    final game = _gameWithPuzzle(40);
    var givenPos = (-1, -1, 0);
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        if (game.grid[r][c].isGiven) {
          givenPos = (r, c, game.grid[r][c].value!);
        }
      }
    }

    game.selectCell(givenPos.$1, givenPos.$2);

    expect(game.highlightNumber, givenPos.$3);
  });

  test('completing a row fires a region effect and marks it complete', () {
    final game = _gameWithPuzzle(40);

    const row = 0;
    for (var c = 0; c < 9; c++) {
      final cell = game.grid[row][c];
      if (cell.isGiven) continue;
      game.selectCell(row, c);
      game.inputNumber(cell.solution);
    }

    expect(game.completedRows.contains(row), isTrue);
    expect(game.activeEffects.any((e) => e.type == RegionType.row && e.index == row), isTrue);
  });

  test('three mistakes end the game', () {
    final game = _gameWithPuzzle(40);

    var madeMistakes = 0;
    for (var r = 0; r < 9 && madeMistakes < GameState.maxMistakes; r++) {
      for (var c = 0; c < 9 && madeMistakes < GameState.maxMistakes; c++) {
        if (game.grid[r][c].isGiven) continue;
        final correct = game.grid[r][c].solution;
        final wrong = correct == 9 ? 1 : correct + 1;
        game.selectCell(r, c);
        game.inputNumber(wrong);
        madeMistakes++;
      }
    }

    expect(game.mistakes, GameState.maxMistakes);
    expect(game.isGameOver, isTrue);
  });

  test('filling the whole board correctly completes the game', () {
    final game = _gameWithPuzzle(50);

    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        final cell = game.grid[r][c];
        if (cell.isGiven) continue;
        game.selectCell(r, c);
        game.inputNumber(cell.solution);
      }
    }

    expect(game.isCompleted, isTrue);
    expect(game.mistakes, 0);
  });
}
