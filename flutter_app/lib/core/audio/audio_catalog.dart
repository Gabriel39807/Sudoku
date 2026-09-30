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
};
