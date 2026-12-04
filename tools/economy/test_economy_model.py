"""Tests del modelo de economia propuesto (ejecutar: python -m unittest tools/economy/test_economy_model.py)."""
import os, sys, unittest
sys.path.insert(0, os.path.dirname(__file__))
import economy_model as m


class TestProposedEconomy(unittest.TestCase):
    def test_xp_penalties_always_matter(self):
        for d in m.XP_BASE:
            clean, one, bad = m.xp_game(d), m.xp_game(d, errors=1), m.xp_game(d, errors=3, hints=2)
            self.assertGreater(clean, one, d)
            self.assertGreater(one, bad, d)

    def test_xp_never_below_quarter_of_base(self):
        for d, b in m.XP_BASE.items():
            self.assertGreaterEqual(m.xp_game(d, errors=9, hints=9, auto=True), round(b * .25), d)

    def test_xp_grows_with_difficulty(self):
        vals = [m.xp_game(d) for d in ("easy", "intermediate", "hard", "expert", "evil", "mythic")]
        self.assertEqual(vals, sorted(vals))

    def test_prices_rise_with_rarity(self):
        for table in (m.AVATAR, m.FRAME):
            for lo, hi in zip(m.RARITY, m.RARITY[1:]):
                self.assertLess(max(table[lo]), min(table[hi]), (lo, hi))

    def test_frame_ratio_between_1_and_2(self):
        for r in m.RARITY:
            ratio = (sum(m.FRAME[r]) / len(m.FRAME[r])) / (sum(m.AVATAR[r]) / len(m.AVATAR[r]))
            self.assertTrue(1.0 <= ratio <= 2.0, (r, ratio))

    def test_regular_completes_catalog_in_about_a_year(self):
        inc = m.income("regular")
        days = m.catalog_total() / (inc["gems"] - m.GEM_SINK["regular"])
        self.assertTrue(300 <= days <= 500, days)

    def test_first_common_item_under_three_days(self):
        inc = m.income("regular")
        self.assertLess(min(m.AVATAR["comun"]) / (inc["gems"] - m.GEM_SINK["regular"]), 3)

    def test_wheel_is_a_sink_not_a_source(self):
        ev = m.wheel_ev()
        self.assertLess(ev["return_pct"], 100)
        self.assertGreater(ev["return_pct"], 50)
        self.assertLessEqual(ev["empty_pct"], 10)

    def test_hint_is_affordable(self):
        inc = m.income("regular")
        self.assertLess(8 / inc["tokens"], 0.20)  # una pista < 20 % de las fichas de un dia

    def test_income_scales_with_profile(self):
        c, r, d = (m.income(p) for p in ("casual", "regular", "dedicado"))
        for k in ("gems", "tokens", "xp"):
            self.assertLess(c[k], r[k]); self.assertLess(r[k], d[k])

    def test_level_curve_matches_dart(self):
        self.assertEqual(m.cum_xp(100), 273190)
        self.assertEqual(m.xp_for_level(50), 3030)


if __name__ == "__main__":
    unittest.main(verbosity=2)
