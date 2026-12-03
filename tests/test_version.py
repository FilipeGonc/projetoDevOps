import pathlib
import unittest

BASE_DIR = pathlib.Path(__file__).resolve().parent.parent


class TestVersionConsistency(unittest.TestCase):
    def test_html_matches_version_file(self):
        version = (BASE_DIR / "VERSION").read_text(encoding="utf-8").strip()
        html = (BASE_DIR / "app" / "index.html").read_text(encoding="utf-8")
        expected_tag = f"<p>versao={version}</p>"
        self.assertIn(
            expected_tag,
            html,
            f"Divergência detectada: esperado '{expected_tag}' em app/index.html",
        )


if __name__ == "__main__":
    unittest.main()
