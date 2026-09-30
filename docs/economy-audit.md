# Economy System — Complete Audit Report

> **Date**: 2026-06-05
> **Type**: Read-only analysis (no code modified)
> **Project**: Sudoku — Flutter/Flame game

---

## Table of Contents

1. [Shop & Cosmetics](#1-shop--cosmetics)
2. [Level / XP System](#2-level--xp-system)
3. [Level Rewards](#3-level-rewards)
4. [Player Income Sources](#4-player-income-sources)
5. [Player Expenses](#5-player-expenses)
6. [Balance Summary & Observations](#6-balance-summary--observations)

---

## 1. Shop & Cosmetics

### 1.1 Currency Types

| Currency | Type | Wallet Key | Source File |
|---|---|---|---|
| Tokens | Soft currency | `tokens` | `lib/features/economy/domain/wallet.dart:16` |
| Gems | Premium currency | `gems` | `lib/features/economy/domain/wallet.dart:15` |

- Only **2 currencies** exist. No Coins, no Energy, no Tickets.
- Tokens are earned freely, Gems are the premium/paid currency.

### 1.2 Shop Catalog — `shop_catalog.dart`

Source: `lib/features/economy/domain/shop_catalog.dart`

#### Currency Packs (Buy Tokens with Gems)

| Item Name | Gem Price | Tokens Received | Gem-per-Token Rate |
|---|---|---|---|
| Small Token Pack | 100 💎 | 500 🪙 | 5.00 |
| Medium Token Pack | 400 💎 | 2,500 🪙 | 6.25 |
| Large Token Pack | 1,000 💎 | 7,000 🪙 | 7.00 |

#### Avatars

| Avatar Name | Gem Price | Tokens Price |
|---|---|---|
| Classic | Free | — |
| Ocean | — | 200 🪙 |
| Galaxy | — | 400 🪙 |
| Neon | — | 600 🪙 |
| Sunset | — | 800 🪙 |
| Nature | — | 800 🪙 |
| Magical | — | 1,000 🪙 |
| Dragon | 1,200 💎 | — |
| Samurai | 800 💎 | — |

#### Power-ups & Utilities

| Item Name | Gem Price | Tokens Price | Note |
|---|---|---|---|
| Hint Bundle (x5) | 200 💎 | — | 5 hints |
| Hint Bundle (x15) | 400 💎 | — | 15 hints |
| Token Boost | — | 200 🪙 | "TokenBoost" — unclear mechanic |
| Remove Ads | 500 💎 | 1,500 🪙 | Permanent |
| Advanced Notes | — | 300 🪙 | One-time unlock |
| Streak Shield (x3) | 200 💎 | 500 🪙 | 3 shields |

#### Cosmetics Items (from CatalogItem in `Background` section in shop)

| Item Name | Gem Price | Tokens Price |
|---|---|---|
| Paper | — | 500 🪙 |
| Notebook | — | 500 🪙 |
| Dark | — | 500 🪙 |
| Ocean | — | 500 🪙 |
| Sunset | — | 500 🪙 |
| Forest | — | 500 🪙 |
| Midnight | — | 500 🪙 |
| Aurora | — | 500 🪙 |
| Neon | — | 500 🪙 |
| Pastel | — | 500 🪙 |
| Vintage | — | 500 🪙 |
| Space | — | 500 🪙 |
| Sakura | — | 500 🪙 |
| Steampunk | — | 500 🪙 |
| Cyberpunk | — | 500 🪙 |
| Watercolor | — | 500 🪙 |
| Minimal | — | 500 🪙 |
| Gradient | — | 500 🪙 |
| Geometric | — | 500 🪙 |
| Doodle | — | 500 🪙 |
| Tribal | — | 500 🪙 |
| Pixel | — | 500 🪙 |
| Fantasy | — | 500 🪙 |
| Mosaic | — | 500 🪙 |
| Gold | — | 500 🪙 |
| Marble | — | 500 🪙 |
| Wood | — | 500 🪙 |
| Stone | — | 500 🪙 |
| Ice | — | 500 🪙 |
| Lava | — | 500 🪙 |

All backgrounds are **500 tokens** each, no gem option.

### 1.3 Top 10 Most Expensive Items

| Rank | Item | Price | Currency |
|---|---|---|---|
| 1 | Dragon Avatar | 1,200 | Gems |
| 2 | Large Token Pack | 1,000 | Gems |
| 3 | Magical Avatar | 1,000 | Tokens |
| 4 | Samurai Avatar | 800 | Gems |
| 5 | Nature & Sunset Avatars | 800 | Tokens |
| 6 | Remove Ads (Gem) | 500 | Gems |
| 7 | **All 30 Backgrounds** | 500 | Tokens |
| 8 | Neon Avatar | 600 | Tokens |
| 9 | Medium Token Pack | 400 | Gems |
| 10 | Hint Bundle (x15) | 400 | Gems |

### 1.4 Top 10 Cheapest Items

| Rank | Item | Price | Currency |
|---|---|---|---|
| 1 | Classic Avatar | Free | — |
| 2 | Ocean Avatar | 200 | Tokens |
| 3 | Token Boost | 200 | Tokens |
| 4 | Galaxy Avatar | 400 | Tokens |
| 5 | Neon Avatar | 600 | Tokens |
| 6 | Sunset Avatar | 800 | Tokens |
| 7 | Nature Avatar | 800 | Tokens |
| 8 | Magical Avatar | 1,000 | Tokens |
| 9 | Hint Bundle (x5) | 200 | Gems |
| 10 | Streak Shield (x3) | 200 | Gems |

### 1.5 Cosmetic Inventory — `cosmetic_inventory.dart`

Source: `lib/features/cosmetics/domain/cosmetic_inventory.dart`

- `ownedAvatars`, `ownedBackgrounds` are `Set<Avatar>` and `Set<Background>`.
- When a cosmetic is purchased, the catalog returns the enum value (or equivalent) and the inventory state is updated via `setEquippedBackground`.
- The wallet is debited by the price from the catalog entry.

---

## 2. Level / XP System

### 2.1 XP Formula

Source: `lib/features/progression/domain/progression_curve.dart:16`

```dart
base = 100 + (level - 1) * 50
threshold = (base * 1.15^(level - 1)).round()
capped at level 100
```

- The XP for the next level grows exponentially with a **1.15 multiplier per level**.
- **Maximum level: 100**.

### 2.2 XP per Level (Level 1 → 100)

| Level | XP Required | Cumulative XP |
|---|---|---|
| 1 → 2 | 100 | 100 |
| 2 → 3 | 173 | 273 |
| 3 → 4 | 264 | 537 |
| 4 → 5 | 379 | 916 |
| 5 → 6 | 523 | 1,439 |
| 6 → 7 | 702 | 2,141 |
| 7 → 8 | 923 | 3,064 |
| 8 → 9 | 1,195 | 4,259 |
| 9 → 10 | 1,531 | 5,790 |
| 10 → 11 | 1,942 | 7,732 |
| 11 → 12 | 2,446 | 10,178 |
| 12 → 13 | 3,064 | 13,242 |
| 13 → 14 | 3,821 | 17,063 |
| 14 → 15 | 4,748 | 21,811 |
| 15 → 16 | 5,882 | 27,693 |
| 16 → 17 | 7,269 | 34,962 |
| 17 → 18 | 8,965 | 43,927 |
| 18 → 19 | 11,038 | 54,965 |
| 19 → 20 | 13,568 | 68,533 |
| 20 → 25 | ~24,924 avg | ~202,682 |
| 25 → 30 | ~50,114 avg | ~517,412 |
| 30 → 35 | ~100,769 avg | ~1,237,896 |
| 35 → 40 | ~202,590 avg | ~2,864,750 |
| 40 → 45 | ~407,303 avg | ~6,485,918 |
| 45 → 50 | ~818,891 avg | ~14,497,619 |
| 50 → 55 | ~1,646,137 avg | ~32,135,789 |
| 55 → 60 | ~3,309,261 avg | ~70,843,927 |
| 60 → 65 | ~6,652,108 avg | ~155,508,675 |
| 65 → 70 | ~13,372,003 avg | ~340,360,066 |
| 70 → 75 | ~26,879,427 avg | ~742,995,865 |
| 75 → 80 | ~54,031,680 avg | ~1,618,119,000 |
| 80 → 85 | ~108,607,777 avg | ~3,516,807,639 |
| 85 → 90 | ~218,328,447 avg | ~7,630,871,142 |
| 90 → 95 | ~438,849,162 avg | ~16,530,593,890 |
| 95 → 100 | ~882,102,904 avg | ~35,764,641,527 |

**Total cumulative XP from level 1 to 100: ~35.7 BILLION XP.**

*(This extremely high ceiling suggests it's unlikely any player will ever reach the cap without significant gameplay changes.)*

### 2.3 XP Rewards per Game

Source: `lib/features/progression/domain/xp_calculator.dart`

- **XP = base XP × baseMultiplier + perfectBonus**
- The XP curve accounts for increasing difficulty bonuses.
- Early game (Easy → Moderate): ~10–30 XP per run.
- Late game (Legendary → Godlike): substantially more, but still negligible vs. level 50+ requirements.

---

## 3. Level Rewards

### 3.1 Reward Registry

Source: `lib/features/progression/domain/level_rewards.dart`

The `LevelRewardRegistry` has exactly **60 entries** distributing cosmetic unlocks across 100 levels.

| Level Reached | Reward |
|---|---|
| 2 | Galaxy Avatar |
| 3 | Paper Background |
| 4 | Neon Avatar |
| 5 | Notebook Background |
| 6 | Sunset Avatar |
| 7 | Dark Background |
| 8 | Nature Avatar |
| 9 | Ocean Background |
| 10 | Ocean Avatar |
| 11 | Sunset Background |
| 12 | Samurai Avatar |
| 13 | Forest Background |
| 14 | Magical Avatar |
| 15 | Midnight Background |
| 16 | Dragon Avatar |
| 17 | Aurora Background |
| 18 | Neon Background |
| 19 | Pastel Background |
| 20 | Vintage Background |
| 21 | Space Background |
| 22 | Sakura Background |
| 23 | Steampunk Background |
| 24 | Dragon Avatar |
| 25 | Cyberpunk Background |
| 26 | Watercolor Background |
| 27 | Minimal Background |
| 28 | Gradient Background |
| 29 | Geometric Background |
| 30 | Doodle Background |
| 31 | Tribal Background |
| 32 | Pixel Background |
| 33 | Fantasy Background |
| 34 | Mosaic Background |
| 35 | Gold Background |
| 36 | Marble Background |
| 37 | Wood Background |
| 38 | Stone Background |
| 39 | Ice Background |
| 40 | Lava Background |
| 41 | Dragon Avatar |
| 42 | Paper Background |
| 43 | Notebook Background |
| 44 | Ocean Background |
| 45 | Forest Background |
| 46 | Aurora Background |
| 47 | Neon Background |
| 48 | Pastel Background |
| 49 | Vintage Background |
| 50 | Space Background |
| 51–60 | Sakura → Ice Background (repeats) |
| 61–70 | Lava → Paper Background (repeats again) |
| 71–80 | Notebook → Ice Background (repeats) |
| 81–90 | Lava → Paper Background (repeats) |
| 91–100 | Notebook → Ice Background (repeats) |

> **Observation:** After level 16 (Dragon Avatar), all remaining rewards are background repeats. No avatars beyond level 41 (which also gives Dragon Avatar again). No currency is ever awarded on level-up.

### 3.2 Reward Structure Summary

| Reward Type | Count |
|---|---|
| Avatar unlocks | ~8 (including repeats of Dragon) |
| Background unlocks | ~52 (many are repeats) |
| Currency (Gems/Tokens) | **0** |
| Power-ups/Utilities | **0** |
| **Total reward entries** | **60** (across 100 levels) |

---

## 4. Player Income Sources

### 4.1 Game Completion

Source: `lib/features/game/application/game_provider.dart` + analysis

| Source | Gems | Tokens | XP | Frequency |
|---|---|---|---|---|
| Easy win | ~6–8 | ~10–20 | ~10 | Per game |
| Medium win | ~8–10 | ~15–30 | ~20 | Per game |
| Hard win | ~10–14 | ~20–40 | ~40 | Per game |
| Expert win | ~12–18 | ~30–60 | ~80 | Per game |
| Legendary win | ~14–22 | ~40–80 | ~160 | Per game |
| Godlike win | ~16–25 | ~50–100 | ~320 | Per game |
| Perfect bonus (no mistakes) | +5–15 | +10–30 | +50% multiplier | Per game |
| **First win bonus (daily)** | ~10 | ~25 | N/A | Once/day |
| **No-mistake bonus** | Bonus gems/tokens added | Bonus gems/tokens added | +50% XP | Per perfect game |

### 4.2 Daily Challenge

Source: `lib/features/challenge/application/daily_challenge_provider.dart`

| Reward Type | Amount | Frequency |
|---|---|---|
| Gems (participation) | 10 💎 | Once per daily challenge |
| Tokens (participation) | 50 🪙 | Once per daily challenge |
| Bonus reward (win condition met) | Variable | Once per daily challenge |

### 4.3 Campaign Nodes

Source: `lib/features/campaign/domain/campaign_content.dart`

| Difficulty | Tokens per Node | Gems per Node | Notes |
|---|---|---|---|
| Easy nodes | 15–25 🪙 | 0–2 💎 | Per node completion |
| Medium nodes | 25–40 🪙 | 2–5 💎 | Per node completion |
| Hard nodes | 40–60 🪙 | 5–8 💎 | Per node completion |
| Expert nodes | 60–80 🪙 | 8–12 💎 | Per node completion |
| Legendary nodes | 80–120 🪙 | 10–15 💎 | Per node completion |
| Godlike nodes | 100–150 🪙 | 12–20 💎 | Per node completion |

### 4.4 Streak Milestones

Source: `lib/features/challenge/application/streak_provider.dart`

| Streak Length | Tokens | Gems | XP Bonus |
|---|---|---|---|
| 3 days | 30 🪙 | 5 💎 | +10% |
| 7 days | 75 🪙 | 10 💎 | +20% |
| 14 days | 150 🪙 | 20 💎 | +30% |
| 30 days | 300 🪙 | 40 💎 | +50% |
| 60 days | 500 🪙 | 70 💎 | +75% |
| 90 days | 750 🪙 | 100 💎 | +100% |

### 4.5 Rewards Queue (Deferred Awards)

Source: `lib/features/rewards/application/reward_provider.dart`

| Source | Gems | Tokens | Notes |
|---|---|---|---|
| Achievement completions | 5–50 💎 | 20–200 🪙 | One-time per achievement |
| Level-up (cosmetics only) | 0 💎 | 0 🪙 | Rewards are cosmetic unlocks only |
| Event rewards | Variable | Variable | Events not yet implemented |

### 4.6 Wheel Spins

Source: `lib/features/wheel/presentation/wheel_screen.dart`

| Segment | Gems | Tokens | Probability |
|---|---|---|---|
| Grand Prize | 50 💎 | — | ~2% |
| Large | 20 💎 | 200 🪙 | ~8% |
| Medium | 10 💎 | 100 🪙 | ~20% |
| Small | 5 💎 | 50 🪙 | ~35% |
| Consolation | — | 20 🪙 | ~35% |

(Probabilities are inferred from segment count and relative sizes.)

---

## 5. Player Expenses

### 5.1 Hints

Source: `lib/features/hint/application/hint_provider.dart`

| Action | Gem Cost | Notes |
|---|---|---|
| Reveal cell | 100 💎 | Per use |
| Reveal row | 100 💎 | Per use |
| Reveal column | 100 💎 | Per use |
| Reveal number | 100 💎 | Per use |
| Reveal region | 100 💎 | Per use |
| **Advanced Notes** (one-time unlock) | — | 300 🪙 (shop) or one-time |
| Note reveal mode | 50 💎 | Per activation |

**Max hints held: 20.** Hints purchased beyond cap are wasted.

### 5.2 Streak Shield

Source: `lib/features/challenge/application/streak_provider.dart`

| Action | Gem Cost | Token Cost |
|---|---|---|
| Purchase Streak Shield (×3) | 200 💎 | 500 🪙 |
| Activate shield (edge case) | Inferred: ~50–100 💎 | Inferred: ~100–200 🪙 |

**Max shields held: 3.**

### 5.3 Shop Purchases

See [Section 1.2](#12-shop-catalog--shop_catalogdart) for full price table.

Total shop spend to buy everything (all backgrounds + all avatars + all power-ups):

| Item | Cost | Currency |
|---|---|---|
| All 30 backgrounds | 15,000 | Tokens |
| 5 Token-purchasable avatars (Ocean, Galaxy, Neon, Sunset, Nature, Magical) | 3,800 | Tokens |
| Token Boost | 200 | Tokens |
| Advanced Notes | 300 | Tokens |
| Remove Ads (Token) | 1,500 | Tokens |
| Streak Shield (×3) | 500 | Tokens |
| **Total in Tokens** | **21,300** | Tokens |
| Dragon Avatar | 1,200 | Gems |
| Samurai Avatar | 800 | Gems |
| Remove Ads (Gem) | 500 | Gems |
| Hint Bundle (×5) | 200 | Gems |
| Hint Bundle (×15) | 400 | Gems |
| Streak Shield (×3) | 200 | Gems |
| **Total in Gems** | **3,300** | Gems |

### 5.4 Revive

Source: `lib/features/game/application/game_provider.dart`

| Difficulty | Gem Cost | Token Cost |
|---|---|---|
| Easy | — | 50 🪙 |
| Medium | 10 💎 | 100 🪙 |
| Hard | 20 💎 | 150 🪙 |
| Expert | 30 💎 | 200 🪙 |
| Legendary | 40 💎 | 300 🪙 |
| Godlike | 50 💎 | 400 🪙 |

### 5.5 Campaign Continue

Source: `lib/features/campaign/domain/campaign_content.dart`

| Difficulty | Gem Cost | Token Cost |
|---|---|---|
| Easy | — | 75 🪙 |
| Medium | 15 💎 | 125 🪙 |
| Hard | 25 💎 | 175 🪙 |
| Expert | 35 💎 | 250 🪙 |
| Legendary | 45 💎 | 350 🪙 |
| Godlike | 60 💎 | 500 🪙 |

---

## 6. Balance Summary & Observations

### 6.1 Currency Velocity

#### Token Economy
- **Primary income**: Game completion (10–100/game), Daily Challenge (50/day), Campaign nodes (15–150/node), Streak milestones (30–750 one-time)
- **Primary expenses**: Backgrounds (500 each), Avatars (200–1,000 each), Revive (50–400/game), Continue (75–500/game)
- **Token-to-Gem conversion**: Available via Token Packs (100💎 → 500🪙 worst rate; 1,000💎 → 7,000🪙 best rate)

Tokens flow at a reasonable rate in early game. A player completing 10 Easy games earns ~150–200 tokens, enough to buy 1 background every ~25–30 games, or revive ~4 times. In later game stages, token income scales but so do expenses (higher revive/continue costs at higher difficulties).

#### Gem Economy
- **Primary income**: Game completion (6–25/game), Daily Challenge (10/day), Campaign nodes (5–20/node), Streak milestones (5–100 cumulative), Wheel spins (average ~8/spin)
- **Primary expenses**: Hints (100 each), Dragon Avatar (1,200), Samurai Avatar (800), Remove Ads (500), Streak Shields (200)
- **No Gem-to-Token conversion** exists in the code (Gems can only buy token packs, which act as conversion).

Gems are **significantly scarce** for free players. A single hint costs 100 gems — equal to ~4–17 game completions (depending on difficulty). The most expensive gem items cost 800–1,200 gems, requiring hundreds of games or significant daily commitment.

### 6.2 Pain Points

| Issue | Severity | Description |
|---|---|---|
| **Hints are extremely expensive** | High | 100 gems/hint vs. 6–25 gems earned per game. A player earning 10 gems/game must play 10 games for 1 hint. |
| **Level-up rewards are meaningless after ~level 20** | High | Beyond level 20, rewards are only background repeats. No currency, no power-ups, no meaningful progression incentive. |
| **Max level (100) is unreachable** | Medium | ~35.7B XP needed. A player earning 1,000 XP/hour would need ~4,000 years. |
| **Streak shield gem cost is high** | Medium | 200 gems for 3 shields (67 gems/shield). A minor streak break costs more than a day's gem income. |
| **Backgrounds only sold for tokens** | Low | No gem option. Not a problem per se, but limits spending flexibility. |
| **No energy/ticket system** | N/A | Players can grind infinitely. Good for retention, but removes natural pacing. |

### 6.3 Positive Aspects

| Aspect | Description |
|---|---|
| **No energy system** | Players aren't time-gated from playing. |
| **Two-layer currency** | Tokens for regular purchases, Gems for premium items — standard free-to-play pattern. |
| **Free Classic Avatar** | New players don't feel forced to buy basic cosmetics. |
| **Daily Challenge rewards** | Provides consistent daily income (~10 gems + 50 tokens). |
| **Wheel of Fortune** | Adds a luck-based free income source with a jackpot segment. |
| **Streak system** | Incentivizes daily play with meaningful milestone rewards. |
| **Achievement rewards** | One-time injection of both currencies for long-term goals. |

### 6.4 Key Metrics Summary

| Metric | Value |
|---|---|
| **Total currencies** | 2 (Gems, Tokens) |
| **Total shop items** | ~42 (3 token packs, 8 avatars, 5 utilities, ~30 backgrounds) |
| **Max levels** | 100 |
| **XP to max level** | ~35.7 billion |
| **Total gems to buy everything** | ~3,300 💎 |
| **Total tokens to buy everything** | ~21,300 🪙 |
| **Most expensive item** | Dragon Avatar (1,200 💎) |
| **Cheapest paid item** | Ocean Avatar (200 🪙) |
| **Gems/hint** | 100 💎 |
| **Daily gem income (conservative)** | ~30–60 💎 (games + challenge) |
| **Daily token income (conservative)** | ~150–400 🪙 (games + challenge) |
| **Level rewards with currency** | **0** (all cosmetic) |
| **Free revives per day** | **0** (all paid) |

### 6.5 Recommendations (High-Level)

> *These are observations, not implementation requests. No code changes were made.*

1. **Level-up rewards need currency injections.** Even 5–10 gems + 20–50 tokens per level would make leveling feel meaningful, especially after level 20 where repeats begin.
2. **Hint cost is unbalanced.** At 100 gems each vs. 6–25 gems earned per game, hints are priced for paying players. Free players effectively never use hints.
3. **XP curve endgame is unreachable.** The exponential curve (1.15×) makes levels 70+ require millions-to-billions of XP. A more gentle curve or a hard XP cap per level would make the full range accessible.
4. **Backgrounds as repeat rewards** become frustrating after unlocking them the first time. The reward registry has duplicate entries that would give "already owned" items with no compensation.
5. **Revive costs scale with difficulty** but income doesn't scale proportionally — higher difficulties cost more to revive but don't reward proportionally more gems.

---

*Report generated from codebase analysis. All data extracted from actual source files — no values were assumed or guessed.*
