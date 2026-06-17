import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_app/logic/sudoku_generator.dart';

bool _isValidGroup(List<int> values) {
  final sorted = [...values]..sort();
  return sorted.length == 9 &&
      const [1, 2, 3, 4, 5, 6, 7, 8, 9]
          .asMap()
          .entries
          .every((e) => sorted[e.key] == e.value);
}

void main() {
  test('generated solution is a valid complete sudoku grid', () {
    final (_, solution) = SudokuGenerator.generate(30);

    for (var r = 0; r < 9; r++) {
      expect(_isValidGroup(solution[r]), isTrue, reason: 'row $r invalid');
    }
    for (var c = 0; c < 9; c++) {
      final col = [for (var r = 0; r < 9; r++) solution[r][c]];
      expect(_isValidGroup(col), isTrue, reason: 'column $c invalid');
    }
    for (var b = 0; b < 9; b++) {
      final br = (b ~/ 3) * 3;
      final bc = (b % 3) * 3;
      final block = [
        for (var r = br; r < br + 3; r++)
          for (var c = bc; c < bc + 3; c++) solution[r][c]
      ];
      expect(_isValidGroup(block), isTrue, reason: 'block $b invalid');
    }
  });

  test('puzzle keeps exactly the requested number of clues', () {
    for (final clues in [50, 40, 30, 26]) {
      final (puzzle, _) = SudokuGenerator.generate(clues);
      final filled = puzzle.expand((row) => row).where((v) => v != 0).length;
      expect(filled, clues);
    }
  });

  test('puzzle cells match the solution where filled', () {
    final (puzzle, solution) = SudokuGenerator.generate(35);
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        if (puzzle[r][c] != 0) {
          expect(puzzle[r][c], solution[r][c]);
        }
      }
    }
  });
}
