"""Modelo de la economia PROPUESTA de Sudoku (fuente unica de los numeros del documento de diseno).

Uso:  python tools/economy/economy_model.py
Solo libreria estandar. Cambia las constantes de arriba y vuelve a ejecutar.
"""
import sys

# ----------------------------------------------------------------- perfiles (supuestos)
MIX = {
    "casual":   dict(easy=.65, intermediate=.25, hard=.10),
    "regular":  dict(easy=.40, intermediate=.25, hard=.15, expert=.10, evil=.06, mythic=.04),
    "dedicado": dict(easy=.20, intermediate=.20, hard=.20, expert=.15, evil=.15, mythic=.10),
}
GAMES = {"casual": 3, "regular": 6, "dedicado": 12}
PERFECT_SHARE = 0.5          # fraccion de partidas sin errores ni pistas
GEM_SINK = {"casual": 8, "regular": 20, "dedicado": 40}   # gemas/dia en consumibles premium

# ----------------------------------------------------------------- ingresos
GEM = dict(easy=(6, 8), intermediate=(8, 10), hard=(10, 12), expert=(12, 15), evil=(15, 18), mythic=(20, 25))
TOK = dict(easy=2, intermediate=3, hard=4, expert=6, evil=8, mythic=12)
TOK_PERFECT = 1
DAILY_GEM, DAILY_TOK = 9, 10
MISSIONS_GEM = (3, 5.5, 10)      # facil, media, dificil (medias)
MISSIONS_TOK = (5, 8, 12)
GEM_BONUS_MEAN = 1.10            # perfecto (+20 %) y rachas, promedio
XP_BASE = dict(easy=40, intermediate=65, hard=100, expert=150, evil=220, mythic=330)
MISSIONS_XP = 60

def xp_game(diff, errors=0, hints=0, auto=False, fast=False, combo=0):
    m = 1.0
    if errors == 0 and hints == 0 and not auto: m += .30
    m += .20 if fast else .10
    m += .10 if combo >= 20 else .05 if combo >= 10 else 0
    m -= min(.30, .10 * hints)
    m -= .15 if errors else 0
    m -= .35 if auto else 0
    return round(XP_BASE[diff] * max(.25, m))

# hitos de racha diaria: dias -> (fichas, gemas)
STREAK = {3: (15, 0), 7: (30, 0), 14: (50, 25), 30: (100, 60), 60: (200, 120), 100: (300, 200)}
def streak_daily_avg(horizon=100):
    t = sum(v[0] for d, v in STREAK.items() if d <= horizon)
    g = sum(v[1] for d, v in STREAK.items() if d <= horizon)
    return t / horizon, g / horizon

def level_gems(l): return 10 if l < 25 else 15 if l < 50 else 20
def level_tokens(l): return 10 if l < 50 else 15

def xp_for_level(l):
    if l >= 50: return 7130 + (l - 50) * 250
    if l >= 26: return 2630 + (l - 25) * 180
    if l >= 11: return 950 + (l - 11) * 120
    return {1: 100, 2: 150, 3: 200, 4: 260, 5: 330, 6: 410, 7: 500, 8: 600, 9: 710, 10: 830}[l]
cum_xp = lambda l: sum(xp_for_level(i) for i in range(1, l))

def income(p):
    mix, n = MIX[p], GAMES[p]
    gems_game = sum(w * (sum(GEM[d]) / 2) for d, w in mix.items()) * n * GEM_BONUS_MEAN
    tok_game = sum(w * TOK[d] for d, w in mix.items()) * n + PERFECT_SHARE * TOK_PERFECT * n
    xp = sum(w * xp_game(d, errors=1) for d, w in mix.items()) * n + MISSIONS_XP
    sg, st = streak_daily_avg()[1], streak_daily_avg()[0]
    gems = gems_game + DAILY_GEM + sum(MISSIONS_GEM) + sg
    tokens = tok_game + DAILY_TOK + sum(MISSIONS_TOK) + st
    return dict(gems=gems, tokens=tokens, xp=xp)

# ----------------------------------------------------------------- cosmeticos (gemas)
RARITY = ["comun", "raro", "epico", "legendario", "mitico"]
AVATAR = {"comun": [100, 100, 120, 130, 150], "raro": [250, 250, 300, 350, 400], "epico": [600, 700, 800, 900],
          "legendario": [1200, 1400, 1600, 1800], "mitico": [2500, 3000]}
FRAME = {"comun": [150, 200], "raro": [400, 500], "epico": [1000, 1200], "legendario": [2000, 2300], "mitico": [3500, 4000]}

def catalog_total():
    return sum(sum(v) for v in AVATAR.values()) + sum(sum(v) for v in FRAME.values())

# ----------------------------------------------------------------- ruleta
WHEEL_NEW = [("token", 5, 14), ("token", 10, 12), ("token", 20, 8), ("token", 40, 3), ("token", 75, 2),
             ("gem", 2, 14), ("gem", 5, 12), ("gem", 10, 8), ("gem", 15, 4),
             ("hint", 1, 12), ("hint", 2, 7), ("hint", 3, 3), ("note", 1, 5), ("note", 2, 2),
             ("x2", 0, 3), ("free", 0, 4), ("empty", 0, 8)]
SPIN_COST = 15
VAL = dict(gem=0.4, hint=8, note=3)   # valor en fichas

def wheel_ev(w=WHEEL_NEW, spin=SPIN_COST):
    tw = sum(x[2] for x in w)
    e = lambda k: sum(a * x for kk, a, x in w if kk == k) / tw
    free = sum(x for k, a, x in w if k == "free") / tw
    val = e("token") + e("gem") * VAL["gem"] + e("hint") * VAL["hint"] + e("note") * VAL["note"] + free * spin
    return dict(total_weight=tw, empty_pct=100 * sum(x for k, a, x in w if k == "empty") / tw, tokens=e("token"), gems=e("gem"),
                value=val, return_pct=100 * val / spin)

if __name__ == "__main__":
    print("Renta diaria propuesta")
    inc = {p: income(p) for p in MIX}
    for p, v in inc.items(): print(f"  {p:9s} gemas={v['gems']:6.1f} fichas={v['tokens']:5.1f} xp={v['xp']:6.0f}")
    tot = catalog_total()
    print(f"\nCatalogo de tienda: {tot} gemas")
    for p, v in inc.items():
        net = v["gems"] - GEM_SINK[p]
        print(f"  {p:9s} dias para completar: {tot / net:5.0f}  (neto {net:.0f} gemas/dia)")
    reg = inc["regular"]["gems"] - GEM_SINK["regular"]
    print("\nDias por item (regular):")
    for r in RARITY:
        a, f = AVATAR[r], FRAME[r]
        print(f"  {r:10s} avatar {min(a)}-{max(a)} = {min(a)/reg:4.1f}-{max(a)/reg:4.1f} d | marco {min(f)}-{max(f)} = {min(f)/reg:4.1f}-{max(f)/reg:4.1f} d | marco/avatar = {(sum(f)/len(f))/(sum(a)/len(a)):.2f}x")
    print("\nRuleta:", {k: round(v, 2) for k, v in wheel_ev().items()})
    print("\nNiveles (dias):")
    for p, v in inc.items():
        print(f"  {p:9s} " + "  ".join(f"L{l}: {cum_xp(l)/v['xp']:5.0f}d" for l in (10, 25, 50, 75, 100)))
    print("  XP acumulado:", {l: cum_xp(l) for l in (10, 25, 50, 75, 100)})
    print("  Gemas por niveles hasta 25/50/100:", *(sum(level_gems(i) for i in range(2, L + 1)) for L in (25, 50, 100)))
    print("  Fichas por niveles hasta 25/50/100:", *(sum(level_tokens(i) for i in range(2, L + 1)) for L in (25, 50, 100)))
    r = inc["regular"]
    print("\nConsumibles (% de la renta de un dia del regular):")
    for n, t, g in [("Pista", 8, 0), ("Protector", 60, 0), ("Escudo", 0, 12), ("Revivir", 0, 25), ("Pack x15 pistas", 90, 0)]:
        print(f"  {n:16s}", f"{t/r['tokens']*100:5.0f}% fichas" if t else f"{g/r['gems']*100:5.0f}% gemas")
