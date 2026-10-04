import 'dart:convert';

import 'package:flutter_app/core/audio/audio_events.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/campaign/application/campaign_provider.dart';
import 'package:flutter_app/features/campaign/domain/campaign_progress.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/progression/application/progression_provider.dart';
import 'package:flutter_app/features/progression/domain/daily_mission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audio plays through a platform plugin that does not exist in unit tests.
class SilentAudio extends AudioService {
  SilentAudio(super.ref);

  @override
  Future<void> play(AudioEvent event) async {}
}

/// A container with saved [progress] and [wallet]. The player is level 8 with no
/// XP so a campaign win does not level up (a level up would pay extra gems and
/// tokens and hide what the level itself paid).
Future<ProviderContainer> campaignContainer({
  CampaignProgress progress = const CampaignProgress(),
  Wallet wallet = const Wallet(),
  Map<String, Object> extraPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    'campaign_progress': jsonEncode(progress.toJson()),
    'economy_wallet': jsonEncode(wallet.toJson()),
    'progression_level': 8,
    'progression_xp': 0,
    'progression_total_xp': 0,
    // One mission a campaign win cannot finish, so wins do not complete random ones.
    'progression_missions': jsonEncode([
      DailyMission(
        id: 'complete_expert',
        title: 'Expert Clear',
        description: 'Completa una partida en Expert',
        target: 1,
        difficulty: MissionDifficulty.elite,
      ).toJson(),
    ]),
    'progression_missions_date': DailyMission.todayKey(),
    ...extraPrefs,
  });
  final container = ProviderContainer(
    overrides: [audioServiceProvider.overrideWith(SilentAudio.new)],
  );
  await container.read(campaignProvider.notifier).ready;
  await container.read(walletProvider.notifier).ready;
  await container.read(playerLevelProvider.notifier).ready;
  return container;
}
