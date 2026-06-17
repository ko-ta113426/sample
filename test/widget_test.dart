import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku_app/main.dart';
import 'package:sudoku_app/models/difficulty.dart';

void main() {
  testWidgets('home screen lists all six difficulty levels', (tester) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.pumpAndSettle();

    for (final difficulty in Difficulty.values) {
      expect(find.text(difficulty.label), findsOneWidget);
    }
  });
}
