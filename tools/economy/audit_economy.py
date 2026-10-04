"""Auditoria de la economia: lee el codigo Dart REAL y comprueba reglas de balance.

Uso:  python tools/economy/audit_economy.py
Cada comprobacion imprime OK / FALLA. Salida 1 si hay FALLA.
Solo usa la libreria estandar (no necesita Flutter).
"""
import os, re, sys, collections

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
APP = os.path.join(ROOT, "flutter_app")
LIB = os.path.join(APP, "lib")
F = lambda *p: os.path.join(LIB, "features", *p)
read = lambda p: open(p, encoding="utf-8").read()
# Single place for the economy numbers (see EconomyConfig); the audit reads it next to the files that use it.
CONFIG = read(os.path.join(LIB, "features", "economy", "domain", "economy_config.dart"))

results = []
def check(name, ok, detail=""):
    results.append((ok, name, detail))
    print(f"  [{'OK   ' if ok else 'FALLA'}] {name}" + (f"  -> {detail}" if detail else ""))

RARITY_ORDER = ["common", "rare", "epic", "legendary", "mythic"]

# ---------------------------------------------------------------- tienda
print("== Tienda y precios")
shop = read(F("economy", "domain", "shop_catalog.dart"))
def entries(section):
    m = re.search(r"static const List<ShopAvatar> %s = \[(.*?)\n  \];" % section, shop, re.S)
    return re.findall(r"ShopAvatar\(id: '([^']+)', name: '([^']+)', gemCost: (\d+), rarity: '([^']+)'\)", m.group(1)) if m else []
av, fr = entries("premiumAvatars"), entries("premiumAvatarFrames")
check("Hay avatares y marcos en la tienda", len(av) > 0 and len(fr) > 0, f"{len(av)} avatares, {len(fr)} marcos")
ids = [e[0] for e in av + fr]
check("IDs de tienda unicos", len(ids) == len(set(ids)))
def by_rarity(es):
    d = collections.defaultdict(list)
    for _, _, c, r in es: d[r].append(int(c))
    return d
for label, es in (("avatares", av), ("marcos", fr)):
    d = by_rarity(es); ok = True; det = []
    for lo, hi in zip(RARITY_ORDER, RARITY_ORDER[1:]):
        if d[lo] and d[hi] and max(d[lo]) >= min(d[hi]): ok = False; det.append(f"{lo} max {max(d[lo])} >= {hi} min {min(d[hi])}")
    check(f"Precio sube con la rareza ({label})", ok, "; ".join(det))
da, dfr = by_rarity(av), by_rarity(fr)
ratios = {r: (sum(dfr[r]) / len(dfr[r])) / (sum(da[r]) / len(da[r])) for r in RARITY_ORDER if da[r] and dfr[r]}
check("Marco cuesta 1.0x-2.0x el avatar de su misma rareza", all(1.0 <= v <= 2.0 for v in ratios.values()),
      ", ".join(f"{r}:{v:.1f}x" for r, v in ratios.items()))
total = sum(int(e[2]) for e in av + fr)
check("Catalogo completo cuesta entre 25.000 y 40.000 gemas", 25000 <= total <= 40000, f"{total} gemas")
cons = re.findall(r"ShopConsumable\(id: '([^']+)'", shop)
check("Al menos 8 consumibles distintos en la tienda", len(cons) >= 8, f"hay {len(cons)}: {', '.join(cons)}")
ncost = re.findall(r"gemCost", re.search(r"class ShopConsumable.*?\n}", shop, re.S).group(0))
check("Algun consumible se paga con gemas (sumidero de gemas)", len(ncost) > 0, "ShopConsumable solo tiene tokenCost" if not ncost else "")

# ---------------------------------------------------------------- wallet
print("\n== Cartera")
wal = read(F("economy", "domain", "wallet.dart"))
caps = dict(re.findall(r"static const (max\w+) = (\d+);", CONFIG))
check("Topes de consumibles definidos", len(caps) >= 3, str(caps))
check("Tope de pistas >= 30", int(caps.get("maxHints", 0)) >= 30, f"maxHints={caps.get('maxHints')}")
fields = re.findall(r"final int (\w+Consumables|streakShields);", wal)
check("Cartera maneja >= 8 tipos de consumible", len(fields) >= 8, f"maneja {len(fields)}: {', '.join(fields)}")

# ---------------------------------------------------------------- XP
print("\n== XP por partida")
xp = read(F("progression", "domain", "xp_calculator.dart"))
def table(name):
    m = re.search(r"static const %s = <String, int>\{(.*?)\};" % name, CONFIG, re.S)
    return {k: int(v) for k, v in re.findall(r"'(\w+)': (\d+)", m.group(1))} if m else {}
def const(name):
    m = re.search(r"static const %s = ([\d.]+);" % name, CONFIG)
    return float(m.group(1)) if m else None
base = table("xpBaseByDifficulty")
check("Las bases de XP son las del spec (40/65/100/150/220/330)",
      base == {"easy": 40, "intermediate": 65, "hard": 100, "expert": 150, "evil": 220, "mythic": 330}, str(base))
check("No hay tope de XP por dificultad ni bonus planos de filas/columnas/bloques",
      "xpMaxByDifficulty" not in CONFIG and "rowsDone" not in xp and "completionBonus" not in xp)
def xp_game(d, errors=0, hints=0, auto=False):
    m = 1.0
    if errors == 0 and hints == 0 and not auto: m += const("xpCleanBonus")
    m += const("xpUnderTargetBonus")  # termina bajo el tiempo objetivo (no bajo el 80 %)
    if hints: m -= min(const("xpHintPenaltyMax"), const("xpHintPenalty") * hints)
    if errors: m -= const("xpErrorPenalty")
    if auto: m -= const("xpAutocompletePenalty")
    return round(base[d] * max(const("xpMinMultiplier"), m))
check("La partida mala rinde menos que la limpia en todas las dificultades",
      all(xp_game(d, 3, 2) < xp_game(d) for d in base),
      "; ".join(f"{d}: limpia={xp_game(d)} / 1 error={xp_game(d, 1)} / 3 errores+2 pistas={xp_game(d, 3, 2)}" for d in base))
check("La funcion pura XpCalculator.fromStats existe", "static XpResult fromStats(XpInput" in xp)


# ---------------------------------------------------------------- curva
print("\n== Curva de nivel")
cur = read(F("progression", "domain", "progression_curve.dart"))
def xpl(l):
    if l >= 50: return 7130 + (l - 50) * 250
    if l >= 26: return 2630 + (l - 25) * 180
    if l >= 11: return 950 + (l - 11) * 120
    return {1:100,2:150,3:200,4:260,5:330,6:410,7:500,8:600,9:710,10:830}[l]
check("La curva coincide con las constantes del codigo", "7130 + (level - 50) * 250" in cur or "_endgameBase + (level - 50) * 250" in cur)
check("XP por nivel siempre crece", all(xpl(l + 1) > xpl(l) for l in range(1, 120)))
cum100 = sum(xpl(l) for l in range(1, 100))
check("XP total hasta nivel 100 es alcanzable (< 1.000.000)", cum100 < 1_000_000, f"{cum100:,} XP")

# ---------------------------------------------------------------- recompensas de nivel
print("\n== Recompensas de nivel")
lr = read(F("progression", "domain", "level_rewards.dart"))
levels = sorted(int(x) for x in re.findall(r"LevelReward\(\s*level: (\d+),", lr))
# La tabla del spec 5.5 (5,10,15,20,25,30,40,50,60,75,100) pide "un hito al menos cada 10 niveles hasta el 100"; la regla
# anterior de "cada 5 niveles hasta el 50" la contradice (30 -> 40 -> 50), asi que se alinea con el spec.
check("Hay recompensa al menos cada 10 niveles hasta el 100", all(any(a <= l < a + 10 for l in levels) for a in range(1, 100, 10)),
      f"niveles con recompensa: {levels}")
check("Recompensas de nivel llegan hasta el nivel 100", max(levels) >= 100, f"ultimo nivel con recompensa = {max(levels)}")
granter = read(F("progression", "application", "level_reward_granter.dart"))
check("Subir de nivel da fichas ademas de gemas", "addTokens" in granter and "levelUpTokensFor" in granter and "addGems" in granter)
check("Los hitos de nivel se otorgan de verdad (consumibles, giros y cosmeticos)",
      "addConsumable" in granter and "addExtraSpins" in granter and "unlockAvatar" in granter and "unlockBackground" in granter)

# ---------------------------------------------------------------- ingresos
print("\n== Ingresos")
grc = read(F("economy", "domain", "game_reward_calculator.dart"))
check("Fichas por partida dependen de la dificultad (no fijas en 1) y no hay ficha al azar",
      "gameTokensByDifficulty" in grc and "nextDouble" not in grc and "gameBaseTokens" not in CONFIG)
sp = read(F("challenge", "application", "streak_provider.dart"))
# The streak notifier decides WHEN a milestone is due; the granter pays it.
sg = read(F("challenge", "application", "streak_milestone_granter.dart"))
check("La racha diaria otorga monedas/objetos (no solo texto)",
      "granter.grant" in sp and ("addGems" in sg or "addTokens" in sg or "grantStreakReward" in sg))
rew = read(F("challenge", "presentation", "streak_rewards.dart"))
promised_gems = "+5% GEMS" in rew
hook = read(F("economy", "application", "daily_streak_bonus_provider.dart"))
uses_daily = "streakProvider" in hook
check("El bonus de gemas prometido por la racha diaria se aplica de verdad", not promised_gems or uses_daily,
      "la UI promete '+5% GEMS' a 7 dias pero dailyStreakBonusProvider (el gancho) aun no lee streakProvider" if promised_gems and not uses_daily else "")
dm = read(F("progression", "domain", "daily_mission.dart"))
check("Misiones diarias dan fichas", "tokensReward" in dm)

# ---------------------------------------------------------------- ruleta
print("\n== Ruleta")
# The prize table lives in EconomyConfig.wheelPrizes (wheel_reward.dart builds the segments from it).
segs = re.findall(r"WheelPrizeSpec\('(\w+)', amount: (\d+), weight: (\d+)\)", CONFIG)
tw = sum(int(s[2]) for s in segs)
empty = sum(int(s[2]) for s in segs if s[0] == "empty")
check("Ruleta: 'Try Again' <= 10% de probabilidad", empty / tw <= .10, f"{empty}/{tw} = {empty/tw*100:.1f}%")
tokamt = [int(s[1]) for s in segs if s[0].startswith("token")]
check("Ruleta: premio maximo de fichas >= 5x el precio de un giro (5 fichas)", max(tokamt) >= 25, f"maximo {max(tokamt)} fichas")
tok_ev = sum(int(s[1]) * int(s[2]) for s in segs if s[0].startswith("token")) / tw
check("Ruleta: EV de fichas por giro >= 3 (hoy un giro cuesta 5)", tok_ev >= 3, f"EV = {tok_ev:.2f} fichas/giro")

# ---------------------------------------------------------------- rarezas
print("\n== Rarezas")
sys_enums = {}
for root, _, files in os.walk(LIB):
    for f in files:
        if f.endswith(".dart"):
            t = read(os.path.join(root, f))
            for m in re.finditer(r"enum (\w*Rarity)\s*\{(.*?)\}", t, re.S):
                words = [w for w in re.findall(r"[a-zA-Z]+", re.sub(r"\(.*?\)", "", m.group(2).split(";")[0])) if w[0].islower()]
                sys_enums[m.group(1)] = words[:words.index("get")] if "get" in words else words[:6]
# RewardRarity (wheel) is the size of a wheel prize, not cosmetic rarity: it is a documented, separate concept.
cosmetic_enums = {k: v for k, v in sys_enums.items() if k != "RewardRarity"}
check("Existe UN solo sistema de rareza compartido", list(cosmetic_enums) == ["Rarity"],
      "; ".join(f"{k}={v}" for k, v in cosmetic_enums.items()))
shared_rarity = read(os.path.join(LIB, "shared", "rarity.dart"))
bg = read(F("cosmetics", "domain", "background_cosmetic.dart"))
check("Los fondos tienen rareza 'mitico'", "mythic" in shared_rarity and "shared/rarity.dart" in bg)

# ---------------------------------------------------------------- campania
print("\n== Campania")
cg = read(F("campaign", "presentation", "campaign_game_screen.dart"))
check("Los jefes aplican su mecanica en la partida (tiempo/niebla/sin ayuda)", re.search(r"BossType|bossType|timeAttack|fog", cg) is not None,
      "campaign_game_screen.dart no menciona la mecanica del jefe; solo hay multiplicador de recompensa")
cp = read(F("campaign", "application", "campaign_provider.dart"))
aud = os.path.join(ROOT, "docs", "economy-audit.md")
if os.path.exists(aud):
    paths = set(re.findall(r"`(lib/[\w/\.]+\.dart)", read(aud)))
    missing = sorted(p for p in paths if not os.path.exists(os.path.join(APP, p)))
    check("docs/economy-audit.md solo cita archivos que existen", not missing, f"{len(missing)} de {len(paths)} no existen: {', '.join(missing)}")
    check("docs/economy-audit.md describe el motor correcto", "Flame" not in read(aud), "dice 'Flutter/Flame' y el proyecto no usa Flame")

fails = [r for r in results if not r[0]]
print(f"\n== RESULTADO: {len(results) - len(fails)} OK, {len(fails)} FALLAN de {len(results)}")
sys.exit(1 if fails else 0)
