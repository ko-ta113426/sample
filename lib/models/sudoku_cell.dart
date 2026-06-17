class SudokuCell {
  final int row;
  final int col;
  final int solution;
  final bool isGiven;
  int? value;
  bool isError;

  SudokuCell({
    required this.row,
    required this.col,
    required this.solution,
    required this.isGiven,
    this.value,
    this.isError = false,
  });

  int get blockIndex => (row ~/ 3) * 3 + (col ~/ 3);

  bool get isFilled => value != null;

  bool get isCorrect => value != null && value == solution;

  SudokuCell copy() => SudokuCell(
        row: row,
        col: col,
        solution: solution,
        isGiven: isGiven,
        value: value,
        isError: isError,
      );
}
