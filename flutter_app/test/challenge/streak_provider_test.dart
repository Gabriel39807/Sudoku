import 'dart:convert';
import 'dart:math';

import 'package:flutter_app/features/challenge/application/streak_event.dart';
import 'package:flutter_app/features/challenge/application/streak_milestone_granter.dart';
import 'package:flutter_app/features/challenge/application/streak_provider.dart';
import 'package:flutter_app/features/challenge/data/streak_storage.dart';
import 'package:flutter_app/features/challenge/domain/daily_streak.dart';
import 'package:flutter_app/features/challenge/domain/streak_milestone_grant.dart';
import 'package:flutter_app/features/cosmetics/application/avatar_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/application/cosmetic_inventory_provider.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/economy/application/wallet_provider.dart';
import 'package:flutter_app/features/economy/domain/economy_config.dart';
import 'package:flutter_app/features/economy/domain/wallet.dart';
import 'package:flutter_app/features/wheel/data/wheel_storage.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A test world: a movable clock, the saved data and the container.
class World {
  DateTime now;
  final ProviderContainer container;
  World(this.now, this.container);

  StreakNotifier get streak => container.read(streakProvider.notifier);
  Wallet get wallet => container.read(walletProvider);
  DailyStreak get state => container.read(streakProvider);
  List<StreakEvent> get events => container.read(streakEventProvider);

  /// Wins one daily on the day [days] after the day the world started.
  Future<void> winDay(int days) async {
    now = DateTime(2026, 6, 1 + days, 12);
    await streak.onDailyWin();
  }

  /// Wins on consecutive days 0..[last].
  Future<void> winThrough(int last) async {
    for (var d = 0; d <= last; d++) {
      await winDay(d);
    }
  }

  List<StreakMilestoneReached> get milestoneEvents => events.whereType<StreakMilestoneReached>().toList();
}

Future<World> start({
  Wallet wallet = const Wallet(),
  DailyStreak? saved,
  Map<String, Object> prefs = const {},
  DateTime? now,
  Random? random,
  Object? savedRaw,
}) async {
  SharedPreferences.setMockInitialValues({
    'economy_wallet': jsonEncode(wallet.toJson()),
    if (saved != null) 'daily_streak': jsonEncode(saved.toJson()),
    if (savedRaw != null) 'daily_streak': jsonEncode(savedRaw),
    ...prefs,
  });
  late World world;
  final container = ProviderContainer(overrides: [
    streakClockProvider.overrideWithValue(() => world.now),
    streakMilestoneGranterProvider.overrideWith((ref) => StreakMilestoneGranter(ref, random: random ?? Random(1))),
  ]);
  addTearDown(container.dispose);
  world = World(now ?? DateTime(2026, 6, 1, 12), container);
  await container.read(walletProvider.notifier).ready;
  await container.read(avatarInventoryProvider.notifier).ready;
  await container.read(cosmeticInventoryProvider.notifier).ready;
  await world.streak.ready;
  return world;
}

void main() {
  group('saved streak without milestones (a player from before this feature)', () {
    test('an old saved streak keeps its numbers', () async {
      final w = await start(
        now: DateTime(2026, 6, 10, 12),
        savedRaw: {'currentStreak': 2, 'bestStreak': 5, 'lastDailyDate': '2026-06-09T09:00:00.000'},
      );
      expect(w.state.currentStreak, 2);
      expect(w.state.bestStreak, 5);
    });
  });

  group('onDailyWin: the run', () {
    test('the first win starts a streak of 1 and saves it', () async {
      final w = await start();
      await w.winDay(0);
      expect(w.state.currentStreak, 1);
      expect(w.state.bestStreak, 1);
      final saved = await StreakStorage.load();
      expect(saved.currentStreak, 1);
    });

    test('winning twice on the same day counts once', () async {
      final w = await start();
      await w.winDay(0);
      await w.streak.onDailyWin();
      expect(w.state.currentStreak, 1);
    });

    test('winning on consecutive days adds up', () async {
      final w = await start();
      await w.winThrough(4);
      expect(w.state.currentStreak, 5);
      expect(w.state.bestStreak, 5);
    });

    test('two wins at the same instant (daily + campaign) count once', () async {
      final w = await start();
      await Future.wait([w.streak.onDailyWin(), w.streak.onDailyWin()]);
      expect(w.state.currentStreak, 1);
      expect(w.wallet.tokens, 0);
    });

    test('calls made before the saved streak is read are not lost', () async {
      SharedPreferences.setMockInitialValues({
        'economy_wallet': jsonEncode(const Wallet().toJson()),
        'daily_streak': jsonEncode(
          DailyStreak(currentStreak: 2, bestStreak: 2, lastDailyDate: DateTime(2026, 6, 9), claimedMilestones: const {}).toJson(),
        ),
      });
      final c = ProviderContainer(overrides: [streakClockProvider.overrideWithValue(() => DateTime(2026, 6, 10, 9))]);
      addTearDown(c.dispose);
      // No waiting for `ready`: onDailyWin has to wait by itself.
      await c.read(streakProvider.notifier).onDailyWin();
      expect(c.read(streakProvider).currentStreak, 3);
    });
  });

  group('onDailyWin: shields', () {
    test('a shield covers one missed day and the run continues', () async {
      final w = await start(wallet: const Wallet(streakShields: 2));
      await w.winThrough(4); // streak 5 on day 4
      await w.winDay(6); // day 5 missed
      expect(w.state.currentStreak, 6);
      expect(w.wallet.streakShields, 1);
      expect(w.events.whereType<StreakShieldConsumed>().single.remaining, 1);
      expect(w.events.whereType<StreakLost>(), isEmpty);
    });

    test('shields cover as many days as are missed', () async {
      final w = await start(wallet: const Wallet(streakShields: 3));
      await w.winThrough(4);
      await w.winDay(8); // days 5, 6, 7 missed
      expect(w.state.currentStreak, 6);
      expect(w.wallet.streakShields, 0);
    });

    test('with fewer shields than missed days the streak is lost and the shields are kept', () async {
      final w = await start(wallet: const Wallet(streakShields: 1));
      await w.winThrough(4);
      await w.winDay(7); // days 5 and 6 missed
      expect(w.state.currentStreak, 1);
      expect(w.state.bestStreak, 5);
      expect(w.wallet.streakShields, 1, reason: 'nothing was saved, so nothing is spent');
      expect(w.events.whereType<StreakLost>(), hasLength(1));
      expect(w.events.whereType<StreakShieldConsumed>(), isEmpty);
    });

    test('missing days without shields loses the streak', () async {
      final w = await start();
      await w.winThrough(2);
      await w.winDay(5);
      expect(w.state.currentStreak, 1);
      expect(w.events.whereType<StreakLost>(), hasLength(1));
    });
  });

  group('milestones are paid once', () {
    test('day 3 pays 15 tokens, and only once', () async {
      final w = await start();
      await w.winThrough(1);
      expect(w.wallet.tokens, 0);
      await w.winDay(2);
      expect(w.wallet.tokens, 15);
      expect(w.state.claimedMilestones, {3});
      await w.streak.onDailyWin(); // same day again
      expect(w.wallet.tokens, 15);
      await w.winDay(3);
      expect(w.wallet.tokens, 15, reason: 'day 4 is not a milestone');
    });

    test('day 7 pays 30 tokens and a shield', () async {
      final w = await start();
      await w.winThrough(6);
      // 15 (day 3) + 30 (day 7)
      expect(w.wallet.tokens, 45);
      expect(w.wallet.streakShields, 1);
    });

    test('day 14 pays 50 tokens and 25 gems', () async {
      final w = await start();
      await w.winThrough(13);
      expect(w.wallet.tokens, 15 + 30 + 50);
      expect(w.wallet.gems, 25);
    });

    test('day 30 pays 100 tokens, 60 gems and a roulette spin', () async {
      final w = await start(wallet: const Wallet(streakShields: 3));
      await w.winThrough(29);
      expect(w.wallet.tokens, 15 + 30 + 50 + 100 + 60 /* day 7 shield was at cap */);
      expect(w.wallet.gems, 25 + 60);
      expect(await WheelStorage.getExtraSpins(), 1);
    });

    test('a milestone is not paid again after restarting the app', () async {
      final w = await start();
      await w.winThrough(2);
      expect(w.wallet.tokens, 15);

      // A new process: a new container over the same saved data.
      final again = ProviderContainer(overrides: [streakClockProvider.overrideWithValue(() => w.now)]);
      addTearDown(again.dispose);
      await again.read(walletProvider.notifier).ready;
      await again.read(streakProvider.notifier).ready;
      expect(again.read(streakProvider).currentStreak, 3);
      expect(again.read(walletProvider).tokens, 15);
      await again.read(streakProvider.notifier).onDailyWin();
      expect(again.read(walletProvider).tokens, 15);
    });

    test('the claim is saved BEFORE the reward is handed out: a failure never pays twice', () async {
      SharedPreferences.setMockInitialValues({'economy_wallet': jsonEncode(const Wallet().toJson())});
      late World w;
      final c = ProviderContainer(overrides: [
        streakClockProvider.overrideWithValue(() => w.now),
        streakMilestoneGranterProvider.overrideWith((ref) => _FailingGranter(ref)),
      ]);
      addTearDown(c.dispose);
      w = World(DateTime(2026, 6, 1, 12), c);
      await c.read(walletProvider.notifier).ready;
      await w.streak.ready;

      await w.winThrough(2); // does not throw even though the grant does
      expect(w.state.currentStreak, 3);
      expect((await StreakStorage.load()).claimedMilestones, {3});
      expect(w.wallet.tokens, 0, reason: 'the failing grant paid nothing');
      expect(w.events.whereType<StreakMilestoneReached>(), isEmpty);

      await w.winDay(3);
      expect(w.wallet.tokens, 0, reason: 'and day 3 is not retried');
    });

    test('every milestone pays once through the whole run to day 100', () async {
      final w = await start(wallet: const Wallet(streakShields: 3));
      await w.winThrough(99);
      final reached = w.milestoneEvents.map((e) => e.grant.days).toList();
      expect(reached, [3, 7, 14, 30, 60, 100]);
      expect(w.state.claimedMilestones, {3, 7, 14, 30, 60, 100});
    });
  });

  group('losing the streak', () {
    test('the milestones can be earned again in the next run', () async {
      final w = await start();
      await w.winThrough(2); // day 3: 15 tokens
      expect(w.wallet.tokens, 15);
      await w.winDay(10); // lost, run restarts at 1
      expect(w.state.currentStreak, 1);
      expect(w.state.claimedMilestones, isEmpty);
      await w.winDay(11);
      await w.winDay(12); // streak 3 again
      expect(w.wallet.tokens, 30);
    });

    test('the best streak is kept', () async {
      final w = await start();
      await w.winThrough(4);
      await w.winDay(20);
      expect(w.state.bestStreak, 5);
    });
  });

  group('players that already had a streak before milestones were granted', () {
    test('they get the milestones of the current run once, at load', () async {
      final w = await start(
        now: DateTime(2026, 6, 10, 12),
        savedRaw: {'currentStreak': 14, 'bestStreak': 20, 'lastDailyDate': '2026-06-09T09:00:00.000'},
      );
      // 3, 7 and 14.
      expect(w.wallet.tokens, 15 + 30 + 50);
      expect(w.wallet.gems, 25);
      expect(w.wallet.streakShields, 1);
      expect(w.milestoneEvents.map((e) => e.grant.days), [3, 7, 14]);
      expect(w.state.claimedMilestones, {3, 7, 14});

      // Loading again (next launch) pays nothing more.
      final again = ProviderContainer(overrides: [streakClockProvider.overrideWithValue(() => w.now)]);
      addTearDown(again.dispose);
      await again.read(walletProvider.notifier).ready;
      await again.read(streakProvider.notifier).ready;
      expect(again.read(walletProvider).tokens, 95);
      expect(again.read(streakEventProvider), isEmpty);
    });

    test('and winning the day after pays nothing twice', () async {
      final w = await start(
        now: DateTime(2026, 6, 10, 12),
        savedRaw: {'currentStreak': 6, 'bestStreak': 6, 'lastDailyDate': '2026-06-09T09:00:00.000'},
      );
      expect(w.wallet.tokens, 15, reason: 'day 3 on load');
      await w.streak.onDailyWin(); // day 7 reached now
      expect(w.state.currentStreak, 7);
      expect(w.wallet.tokens, 15 + 30);
    });

    test('a streak that is already lost gets nothing', () async {
      final w = await start(
        now: DateTime(2026, 6, 20, 12),
        savedRaw: {'currentStreak': 14, 'bestStreak': 14, 'lastDailyDate': '2026-06-09T09:00:00.000'},
      );
      expect(w.wallet.tokens, 0);
      expect(w.milestoneEvents, isEmpty);
      // The run is over: a win restarts it, and its milestones start from scratch.
      await w.streak.onDailyWin();
      expect(w.state.currentStreak, 1);
      expect(w.wallet.tokens, 0);
    });

    test('a streak the shields still cover gets its milestones', () async {
      final w = await start(
        wallet: const Wallet(streakShields: 1),
        now: DateTime(2026, 6, 11, 12),
        savedRaw: {'currentStreak': 7, 'bestStreak': 7, 'lastDailyDate': '2026-06-09T09:00:00.000'},
      );
      expect(w.milestoneEvents.map((e) => e.grant.days), [3, 7]);
    });
  });

  group('shield reward at the cap', () {
    test('is paid back in tokens at the shop price and the player is told', () async {
      final w = await start(wallet: const Wallet(streakShields: 3));
      await w.winThrough(6);
      expect(w.wallet.streakShields, 3);
      final grant = w.milestoneEvents.last.grant;
      expect(grant.days, 7);
      expect(grant.shieldsAdded, 0);
      expect(grant.shieldCompensationTokens, EconomyConfig.streakShieldTokenCost);
      expect(w.wallet.tokens, 15 + 30 + EconomyConfig.streakShieldTokenCost);
      expect(grant.summaryLines.join(' | '), contains('inventario lleno'));
    });

    test('with room, the shield is granted and nothing is compensated', () async {
      final w = await start(wallet: const Wallet(streakShields: 2));
      await w.winThrough(6);
      expect(w.wallet.streakShields, 3);
      final grant = w.milestoneEvents.last.grant;
      expect(grant.shieldsAdded, 1);
      expect(grant.shieldCompensationTokens, 0);
    });
  });

  group('60-day chest', () {
    Future<World> reach60({Map<String, Object> prefs = const {}, Random? random}) async {
      final w = await start(wallet: const Wallet(streakShields: 3), prefs: prefs, random: random);
      await w.winThrough(59);
      return w;
    }

    final rareOrBetterAvatars = [for (final a in AvatarCatalog.all) if (a.rarity.index >= Rarity.rare.index) a];

    test('grants an unowned cosmetic of Rare rarity or better', () async {
      final w = await reach60();
      final grant = w.milestoneEvents.firstWhere((e) => e.grant.days == 60).grant;
      expect(grant.cosmetic, isNotNull);
      expect(grant.cosmetic!.rarity.index, greaterThanOrEqualTo(Rarity.rare.index));
      expect(grant.refundGems, 0);
      expect(w.wallet.gems, 25 + 60 + 120, reason: 'gems of days 14, 30 and 60, no refund');
    });

    test('the cosmetic really lands in the matching inventory', () async {
      final w = await reach60();
      final c = w.milestoneEvents.firstWhere((e) => e.grant.days == 60).grant.cosmetic!;
      final owned = [
        ...w.container.read(avatarInventoryProvider).ownedAvatarIds,
        ...w.container.read(avatarInventoryProvider).ownedFrameIds,
        ...w.container.read(cosmeticInventoryProvider).unlockedBackgrounds,
      ];
      expect(owned, contains(c.id));
    });

    test('never repeats something the player already owns', () async {
      // Own every avatar and frame but one Rare-or-better avatar. Backgrounds are not owned.
      final all = [
        for (final a in AvatarCatalog.all) a.id,
        for (final f in AvatarFrameCatalog.all) f.id,
      ];
      final keep = rareOrBetterAvatars.first.id;
      final rareBackgrounds = [
        for (final b in BackgroundCatalog.all)
          if (b.rarity.index >= Rarity.rare.index && !b.isAlwaysUnlocked) b.id,
      ];
      final w = await reach60(prefs: {
        'avatar_owned_ids': jsonEncode([for (final id in all) if (id != keep) id]),
        'avatar_frame_owned_ids': jsonEncode([for (final f in AvatarFrameCatalog.all) f.id]),
      });
      final grant = w.milestoneEvents.firstWhere((e) => e.grant.days == 60).grant;
      expect(grant.cosmetic, isNotNull);
      expect(grant.cosmetic!.id, anyOf(equals(keep), isIn(rareBackgrounds)));
    });

    test('when the player owns every candidate it pays back 35 % of a price in gems', () async {
      final bgIds = [
        for (final b in BackgroundCatalog.all)
          if (b.rarity.index >= Rarity.rare.index) b.id,
      ];
      final w = await reach60(prefs: {
        'avatar_owned_ids': jsonEncode([for (final a in AvatarCatalog.all) a.id]),
        'avatar_frame_owned_ids': jsonEncode([for (final f in AvatarFrameCatalog.all) f.id]),
        'cosmetic_unlocked_backgrounds': jsonEncode(bgIds),
      });
      final grant = w.milestoneEvents.firstWhere((e) => e.grant.days == 60).grant;
      expect(grant.cosmetic, isNull);
      expect(grant.refundGems, greaterThan(0));
      // 35 % of the price of a Rare, Epic or Legendary avatar or frame.
      final prices = <int>{
        for (final a in AvatarCatalog.all)
          if (a.rarity.index >= Rarity.rare.index) (a.gemCost * EconomyConfig.duplicateCosmeticRefund).round(),
        for (final f in AvatarFrameCatalog.all)
          if (f.rarity.index >= Rarity.rare.index) (f.gemCost * EconomyConfig.duplicateCosmeticRefund).round(),
      };
      expect(prices, contains(grant.refundGems));
      expect(w.wallet.gems, 25 + 60 + 120 + grant.refundGems);
    });
  });

  group('100-day frame', () {
    Future<World> reach100({Map<String, Object> prefs = const {}}) async {
      final w = await start(wallet: const Wallet(streakShields: 3), prefs: prefs);
      await w.winThrough(99);
      return w;
    }

    test('unlocks the Legendary frame Llama de Fénix', () async {
      final w = await reach100();
      final grant = w.milestoneEvents.last.grant;
      expect(grant.days, 100);
      expect(grant.cosmetic!.id, 'frame_phoenix');
      expect(grant.cosmetic!.rarity, Rarity.legendary);
      expect(w.container.read(avatarInventoryProvider).ownsFrame('frame_phoenix'), isTrue);
    });

    test('gives another unowned Legendary frame when the player already has it', () async {
      final w = await reach100(prefs: {
        'avatar_frame_owned_ids': jsonEncode(['none', 'frame_phoenix']),
      });
      final grant = w.milestoneEvents.last.grant;
      expect(grant.cosmetic!.id, 'frame_dragon');
      expect(grant.refundGems, 0);
    });

    test('pays back 35 % of its price when the player owns every Legendary frame', () async {
      final w = await reach100(prefs: {
        'avatar_frame_owned_ids': jsonEncode([
          'none',
          for (final f in AvatarFrameCatalog.all)
            if (f.rarity == Rarity.legendary) f.id,
        ]),
      });
      final grant = w.milestoneEvents.last.grant;
      expect(grant.cosmetic, isNull);
      expect(grant.refundGems, (2300 * EconomyConfig.duplicateCosmeticRefund).round());
    });
  });
}

/// A granter that always fails, to prove the claim is saved first.
class _FailingGranter extends StreakMilestoneGranter {
  _FailingGranter(super.ref);

  @override
  Future<StreakMilestoneGrant> grant(DailyStreakMilestone milestone) async {
    throw StateError('boom');
  }
}
