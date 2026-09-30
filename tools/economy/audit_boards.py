"""Auditoria de datos: valida los tableros pregenerados y su declaracion en pubspec/codigo.

Uso:  python tools/economy/audit_boards.py
Sale con codigo 1 si hay fallos. Solo usa la libreria estandar.
"""
import json, os, re, sys, collections

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BOARDS = os.path.join(ROOT, "flutter_app", "assets", "boards")
PUBSPEC = os.path.join(ROOT, "flutter_app", "pubspec.yaml")
REPO = os.path.join(ROOT, "flutter_app", "lib", "features", "game", "data", "board_repository_v2.dart")

failures, warnings = [], []
def fail(m): failures.append(m)
def warn(m): warnings.append(m)

def valid_solution(sol, n, bw, bh):
    rows = [sol[i * n:(i + 1) * n] for i in range(n)]
    want = set(range(1, n + 1))
    if any(set(r) != want for r in rows): return False
    if any(set(rows[r][c] for r in range(n)) != want for c in range(n)): return False
    for br in range(0, n, bh):
        for bc in range(0, n, bw):
            if set(rows[r][c] for r in range(br, br + bh) for c in range(bc, bc + bw)) != want: return False
    return True

def check_board(path, n, bw, bh, label):
    with open(path, encoding="utf-8") as f: b = json.load(f)
    p, s = b.get("puzzle", ""), b.get("solution", "")
    if len(p) != n * n or len(s) != n * n:
        fail(f"{label}: longitud incorrecta ({len(p)}/{len(s)}) en {os.path.basename(path)}"); return None
    if not (p + s).isdigit(): fail(f"{label}: caracteres no numericos en {os.path.basename(path)}"); return None
    sol = [int(c) for c in s]
    if not valid_solution(sol, n, bw, bh): fail(f"{label}: solucion invalida en {os.path.basename(path)}")
    if any(pc != "0" and pc != sc for pc, sc in zip(p, s)): fail(f"{label}: puzzle contradice solucion en {os.path.basename(path)}")
    clues = sum(1 for c in p if c != "0")
    if "clues" in b and b["clues"] != clues: fail(f"{label}: 'clues' declarado={b['clues']} real={clues} en {os.path.basename(path)}")
    return dict(puzzle=p, clues=clues, hash=b.get("hash"))

print("== Datasets por dificultad (9x9)")
expected = dict(easy=1000, intermediate=1000, hard=1000, expert=1000, evil=1000, mythic=500)
seen_puzzles = collections.defaultdict(list)
for diff, cnt in expected.items():
    d = os.path.join(BOARDS, diff)
    allf = sorted(x for x in os.listdir(d) if x.endswith(".json")) if os.path.isdir(d) else []
    files = [x for x in allf if not x.startswith(".")]
    for x in allf:
        if x.startswith("."): warn(f"{diff}: archivo auxiliar {x} dentro de assets (se empaqueta en la app sin uso)")
    clues = []
    for fn in files:
        r = check_board(os.path.join(d, fn), 9, 3, 3, diff)
        if r: clues.append(r["clues"]); seen_puzzles[r["puzzle"]].append(f"{diff}/{fn}")
    status = "OK" if len(files) == cnt else "FALLA"
    if len(files) != cnt: fail(f"{diff}: {len(files)} archivos, el codigo declara {cnt}")
    if clues: print(f"  {diff:12s} {len(files):5d} tableros ({status}) pistas min/media/max = {min(clues)}/{sum(clues)/len(clues):.1f}/{max(clues)}")
dups = {k: v for k, v in seen_puzzles.items() if len(v) > 1}
print(f"  puzzles duplicados dentro de/entre dificultades: {len(dups)}")
for v in dups.values(): fail("puzzle duplicado: " + " == ".join(v))

# solapes de rangos de pistas entre dificultades (indica dificultad mal separada)
print("\n== Campania")
stages = {1: (4, 2, 2, 50), 2: (6, 3, 2, 75), 3: (8, 4, 2, 100), 4: (9, 3, 3, 100)}
camp_root = os.path.join(BOARDS, "campaign")
for st in sorted(os.listdir(camp_root)):
    n_stage = int(st.split("_")[1])
    d = os.path.join(camp_root, st)
    files = sorted(x for x in os.listdir(d) if x.endswith(".json"))
    n, bw, bh, need = stages.get(n_stage, (9, 3, 3, 100))
    bad = 0
    for fn in files:
        if check_board(os.path.join(d, fn), n, bw, bh, st) is None: bad += 1
    ok = len(files) >= need
    print(f"  {st}: {len(files):4d} tableros {n}x{n} (necesarios {need}) -> {'OK' if ok else 'FALTAN'}")
    if not ok: fail(f"{st}: hay {len(files)} y el codigo necesita {need}")
for missing in range(len(os.listdir(camp_root)) + 1, 11):
    fail(f"campania stage_{missing:02d}: SIN tableros (definida en codigo, niveles sin contenido)")
print(f"  mundos con contenido: {len(os.listdir(camp_root))} de 10")

print("\n== pubspec.yaml vs carpetas de tableros")
pub = open(PUBSPEC, encoding="utf-8").read()
declared = set(re.findall(r"- (assets/boards/[^\s]+)", pub))
for st in sorted(os.listdir(camp_root)):
    key = f"assets/boards/campaign/{st}/"
    if key not in declared: fail(f"pubspec.yaml NO declara {key} (los tableros existen pero no se empaquetan: fallaran al cargar en la app)")
for diff in expected:
    if f"assets/boards/{diff}/" not in declared: fail(f"pubspec.yaml no declara assets/boards/{diff}/")

print("\n== Codigo: rutas de carga")
code = open(REPO, encoding="utf-8").read()
m = re.findall(r"stage: (\d+), variant: '([^']+)', levelCount: (\d+)", code)
print(f"  etapas de campania configuradas en board_repository_v2.dart: {len(m)} ({sum(int(x[2]) for x in m)} niveles)")

print("\n== RESULTADO")
for w in warnings: print("  AVISO:", w)
for f in failures: print("  FALLA:", f)
print(f"  {len(failures)} fallos, {len(warnings)} avisos")
sys.exit(1 if failures else 0)
