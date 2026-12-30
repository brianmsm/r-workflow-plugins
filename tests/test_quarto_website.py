"""Check the HTML structure emitted by the navigation, theme and component examples."""

from html.parser import HTMLParser
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from urllib.parse import urljoin


SKILLS = Path(__file__).resolve().parents[1] / "plugins/quarto-publishing/skills"
WEBSITE = SKILLS / "quarto-project-configuration/references/websites.md"
FORMATS = SKILLS / "quarto-format-configuration/references"
COMPONENTS = FORMATS / "html-components.md"
CHECKER = SKILLS / "quarto-render-troubleshooting/scripts/check_html_artifact.py"


def example(path, language):
    block = re.search(
        rf"^```{re.escape(language)}\n(.*?)^```$",
        path.read_text(encoding="utf-8"), re.MULTILINE | re.DOTALL,
    )
    if not block:
        raise AssertionError(f"Missing {language} example in {path}")
    return block[1]


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.url = path.as_uri()
        self.region = "body"
        self.links = set()
        self.scripts = set()
        self.ids = set()
        self.panels = 0
        self.feed(path.read_text(encoding="utf-8"))
        self.close()

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if tag in {"nav", "footer"}:
            self.region = tag
        if tag == "a" and values.get("href"):
            self.links.add((self.region, urljoin(self.url, values["href"])))
        if tag == "script" and values.get("src"):
            self.scripts.add(urljoin(self.url, values["src"]))
        if values.get("id"):
            self.ids.add(values["id"])
        if "course-filter" in (values.get("class") or "").split():
            self.panels += 1

    def handle_endtag(self, tag):
        if tag == self.region:
            self.region = "body"


def write_site(root):
    (root / "reports").mkdir()
    (root / "js").mkdir()
    files = {
        "_quarto.yml": example(WEBSITE, "yaml") + example(COMPONENTS, "yaml")
        + "    theme: course.scss\n",
        "course.scss": example(FORMATS / "quarto-format-configuration.md", "scss"),
        "_controls.html": example(COMPONENTS, "html"),
        "js/totals.js": example(COMPONENTS, "js"),
        "_totals.qmd": "```{=html}\n" + example(COMPONENTS, "{=html}") + "```\n",
        "index.qmd": "# Overview\n\n[Course totals](reports/results.qmd#totals)\n",
        "reports/results.qmd": "---\ntitle: Results\noutput-file: outcomes.html\n---\n\n"
        "## Course totals {#totals}\n\n{{< include /_totals.qmd >}}\n\n"
        "## Another course\n\n{{< include /_totals.qmd >}}\n",
    }
    for name, body in files.items():
        (root / name).write_text(body, encoding="utf-8")


class WebsiteTest(unittest.TestCase):
    def test_nested_links_shared_script_and_repeated_panels(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            env = dict(os.environ, XDG_CACHE_HOME=str(root / "cache"))
            env.pop("QUARTO_PROFILE", None)
            write_site(root)
            subprocess.run(["quarto", "render"], cwd=root, env=env, check=True)
            site = root / "_site"
            index = site / "index.html"
            results = site / "reports/outcomes.html"
            home, detail = Page(index), Page(results)
            self.assertIn(("body", results.as_uri() + "#totals"), home.links)
            self.assertIn("totals", detail.ids)
            self.assertEqual((home.panels, detail.panels), (0, 2))
            for path, page, destination in [(index, home, results), (results, detail, index)]:
                self.assertIn(("nav", destination.as_uri()), page.links)
                self.assertIn(("footer", destination.as_uri()), page.links)
                self.assertIn((site / "js/totals.js").as_uri(), page.scripts)
                checked = subprocess.run(
                    [sys.executable, CHECKER, "--bundle-root", site, path],
                    text=True, capture_output=True,
                )
                self.assertEqual(checked.returncode, 0, checked.stdout + checked.stderr)


if __name__ == "__main__":
    unittest.main()
