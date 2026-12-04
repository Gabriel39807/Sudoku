import 'dart:math';

import 'package:flutter_app/features/economy/domain/game_reward_calculator.dart';
import 'package:flutter_app/features/settings/domain/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';

GameReward _pay({AssistMode mode = AssistMode.classic, int errors = 0}) =>
    GameRewardCalculator.compute(
      GameRewardInput(
        difficulty: 'hard',
        errors: errors,
        hints: 0,
        autoCompleted: false,
        elapsedSeconds: 100000,
        maxCombo: 0,
        assistMode: mode,
      ),
      Random(7),
    );

void main() {
  test('classic and casual pay the same as before', () {
    expect(_pay(mode: AssistMode.casual).xp, _pay().xp);
    expect(_pay(mode: AssistMode.casual).gems, _pay().gems);
  });

  test('expert pays 10 % more XP, extreme 25 % more XP and 20 % more gems', () {
    final base = _pay();
    expect(_pay(mode: AssistMode.expert).xp, (base.xp * 1.10).round());
    expect(_pay(mode: AssistMode.expert).gems, base.gems);
    final extreme = _pay(mode: AssistMode.extreme);
    expect(extreme.xp, (base.xp * 1.25).round());
    expect(extreme.gems, (base.gems * 1.20).round());
    expect(extreme.tokens, base.tokens);
  });

  test('guessing with unlimited errors halves gems and tokens', () {
    final few = _pay(errors: 5);
    final many = _pay(errors: 6);
    expect(many.gems, (few.gems / 2).round());
    expect(many.tokens, few.tokens ~/ 2);
  });
}
