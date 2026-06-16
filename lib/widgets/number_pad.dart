import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_state.dart';
import '../theme/app_theme.dart';

class NumberPad extends StatelessWidget {
  static const double buttonAspectRatio = 0.72;

  const NumberPad({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return Row(
          children: List.generate(9, (i) {
            final number = i + 1;
            final isComplete = game.correctCountFor(number) >= 9;
            final isHighlighted = game.highlightNumber == number;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AspectRatio(
                  aspectRatio: buttonAspectRatio,
                  child: Material(
                    color: isHighlighted ? AppColors.primary : AppColors.boardBackground,
                    borderRadius: BorderRadius.circular(10),
                    elevation: isHighlighted ? 4 : 1,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => game.inputNumber(number),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$number',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: isHighlighted
                                  ? Colors.white
                                  : (isComplete ? AppColors.gridLine : AppColors.primaryDark),
                            ),
                          ),
                          if (isComplete)
                            const Positioned(
                              right: 2,
                              top: 0,
                              child: Text('☑️', style: TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
