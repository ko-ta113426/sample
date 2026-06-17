enum Difficulty {
  beginner,
  easy,
  medium,
  hard,
  expert,
  master,
}

extension DifficultyInfo on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.beginner:
        return '初級';
      case Difficulty.easy:
        return 'やさしい';
      case Difficulty.medium:
        return 'ふつう';
      case Difficulty.hard:
        return '難しい';
      case Difficulty.expert:
        return '上級';
      case Difficulty.master:
        return '達人';
    }
  }

  /// Number of cells left as givens (clues) on the board out of 81.
  int get clueCount {
    switch (this) {
      case Difficulty.beginner:
        return 50;
      case Difficulty.easy:
        return 45;
      case Difficulty.medium:
        return 40;
      case Difficulty.hard:
        return 35;
      case Difficulty.expert:
        return 30;
      case Difficulty.master:
        return 26;
    }
  }
}
