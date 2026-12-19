from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "MQL4" / "Experts" / "XAUUSD_Trend_Pullback.mq4"
SET_FILE = ROOT / "MQL4" / "Experts" / "XAUUSD_Trend_Pullback.set"
README = ROOT / "README.md"


class EaStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_balanced_delimiters(self):
        self.assertEqual(self.source.count("{"), self.source.count("}"))
        self.assertEqual(self.source.count("("), self.source.count(")"))

    def test_strategy_indicators_and_order_send(self):
        for token in ("iMA(", "iRSI(", "iATR(", "OrderSend("):
            self.assertIn(token, self.source)

    def test_risk_controls(self):
        for token in ("RiskPercent", "MaxSpreadPoints", "HasOpenPosition", "MODE_STOPLEVEL"):
            self.assertIn(token, self.source)

    def test_tester_profile_exists(self):
        profile = SET_FILE.read_text(encoding="utf-8")
        for token in ("Timeframe=1", "EmaFastPeriod=50", "EmaSlowPeriod=200", "RiskPercent=0.5"):
            self.assertIn(token, profile)

    def test_readme_has_backtest_section(self):
        self.assertIn("## Backtest", README.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
