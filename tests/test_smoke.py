import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent

class SmokeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.adb = (ROOT / "ara316.adb").read_text(encoding="utf-8", errors="replace")
        cls.readme = (ROOT / "README.md").read_text(encoding="utf-8")
    def test_source_present_and_substantial(self):
        self.assertGreater(len(self.adb), 5000)
    def test_commands_documented_and_in_source(self):
        for cmd in ("solve", "determinant", "inverse"):
            self.assertIn(cmd, self.readme)
            self.assertIn(cmd, self.adb.lower())
    def test_build_instructions(self):
        self.assertIn("gnatmake", self.readme)
    def test_license_declared(self):
        self.assertTrue((ROOT / "LICENSE").exists())
        self.assertIn("MIT", self.readme)

if __name__ == "__main__": unittest.main()
