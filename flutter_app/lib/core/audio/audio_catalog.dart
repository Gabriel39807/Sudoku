import 'audio_events.dart';

/// Maps [AudioEvent] → asset path.
const audioCatalog = <AudioEvent, String>{
  AudioEvent.uiClick: 'assets/audio/ui_click.wav',
  AudioEvent.uiBack: 'assets/audio/ui_back.wav',
  AudioEvent.uiOpen: 'assets/audio/ui_open.wav',
  AudioEvent.uiClose: 'assets/audio/ui_close.wav',
  AudioEvent.numberPlaced: 'assets/audio/number_placed.wav',
  AudioEvent.numberWrong: 'assets/audio/number_wrong.wav',
  AudioEvent.notePlaced: 'assets/audio/note_placed.wav',
  AudioEvent.noteRemoved: 'assets/audio/note_removed.wav',
  AudioEvent.rowCompleted: 'assets/audio/row_completed.wav',
  AudioEvent.columnCompleted: 'assets/audio/column_completed.wav',
  AudioEvent.subgridCompleted: 'assets/audio/subgrid_completed.wav',
  AudioEvent.digitCompleted: 'assets/audio/digit_completed.wav',
  AudioEvent.puzzleCompleted: 'assets/audio/puzzle_completed.wav',
  AudioEvent.levelUp: 'assets/audio/level_up.wav',
  AudioEvent.missionCompleted: 'assets/audio/mission_completed.wav',
  AudioEvent.achievementUnlocked: 'assets/audio/achievement_unlocked.wav',
  AudioEvent.rewardUnlocked: 'assets/audio/reward_unlocked.wav',
  AudioEvent.cosmeticUnlocked: 'assets/audio/cosmetic_unlocked.wav',
  AudioEvent.streakReward: 'assets/audio/streak_reward.wav',
  AudioEvent.purchaseSuccess: 'assets/audio/purchase_success.wav',
  AudioEvent.purchaseFail: 'assets/audio/purchase_fail.wav',
  AudioEvent.dailyClaim: 'assets/audio/daily_claim.wav',
  AudioEvent.hintShown: 'assets/audio/hint_shown.wav',
  AudioEvent.campaignAdvance: 'assets/audio/campaign_advance.wav',
  AudioEvent.chestOpen: 'assets/audio/chest_open.wav',
  AudioEvent.star: 'assets/audio/star.wav',
  AudioEvent.wheelTick: 'assets/audio/wheel_tick.wav',
  AudioEvent.combo2: 'assets/audio/combo_2.wav',
  AudioEvent.combo3: 'assets/audio/combo_3.wav',
  AudioEvent.combo4: 'assets/audio/combo_4.wav',
  AudioEvent.combo5: 'assets/audio/combo_5.wav',
  AudioEvent.combo6: 'assets/audio/combo_6.wav',
  AudioEvent.combo7: 'assets/audio/combo_7.wav',
  AudioEvent.combo8: 'assets/audio/combo_8.wav',
};

const _streakLadder = [
  AudioEvent.numberPlaced,
  AudioEvent.combo2,
  AudioEvent.combo3,
  AudioEvent.combo4,
  AudioEvent.combo5,
  AudioEvent.combo6,
  AudioEvent.combo7,
  AudioEvent.combo8,
];

/// The sound of the [streak]th right number in a row: each one climbs a note.
AudioEvent placedSound(int streak) => _streakLadder[streak.clamp(1, _streakLadder.length) - 1];
