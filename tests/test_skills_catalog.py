"""Exercise a disposable repository with a released plugin and newer edits."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / ".github/scripts/skills_catalog.py"


class SkillsCatalogTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.out = self.root / "site/skills"
        self.git("init", "--quiet")
        self.git("config", "user.name", "Catalog test")
        self.git("config", "user.email", "test@example.invalid")
        self.plugin("one")
        self.pins("one")

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.root, check=True, capture_output=True)

    def plugin(self, name, invalid=None):
        p = self.root / "plugins" / name
        skill = p / "skills/demo"
        (skill / "scripts").mkdir(parents=True)
        for host in ("codex", "claude"):
            manifest = p / f".{host}-plugin/plugin.json"
            manifest.parent.mkdir()
            manifest.write_text(json.dumps(dict(name=name, version="0.1.0")))
        (p / "CHANGELOG.md").write_text("## [0.1.0] - 2026-01-01\n\n- First release.\n")
        (p / "LICENSE").write_text("Test license")
        (p / "README.md").write_text("Plugin-only documentation")
        if invalid != "missing":
            (skill / "SKILL.md").write_text("---\nname: demo\n---\n")
        (skill / "scripts/check.R").write_bytes(b"1 + 1\r\n")
        if invalid == "link":
            (skill / "link").symlink_to("../../README.md")
        self.git("add", "plugins")
        self.git("commit", "-qm", "Release " + name)
        self.git("tag", name + "-v0.1.0")

    def pins(self, *names):
        for path in (".agents/plugins/marketplace.json", ".claude-plugin/marketplace.json"):
            f = self.root / path
            f.parent.mkdir(parents=True, exist_ok=True)
            entries = [dict(name=n, source=dict(ref=n + "-v0.1.0")) for n in names]
            f.write_text(json.dumps(dict(plugins=entries)))

    def build(self, error=None):
        result = subprocess.run([sys.executable, SCRIPT, self.out], cwd=self.root,
                                capture_output=True, text=True)
        if error is None:
            self.assertEqual(result.returncode, 0, result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(error, result.stderr)
            self.assertFalse(self.out.exists())

    def test_only_tagged_skill_files_and_license(self):
        skill = self.root / "plugins/one/skills/demo"
        (skill / "scripts/check.R").write_text("Unreleased edit")
        (skill / "private.txt").write_text("Untracked fixture")
        self.build()
        entry = dict(name="demo", version="0.1.0", files=["LICENSE", "SKILL.md", "scripts/check.R"])
        self.assertEqual(json.loads((self.out / "index.json").read_text()), {"skills": [entry]})
        copies = {str(f.relative_to(self.out)) for f in self.out.rglob("*") if f.is_file()}
        self.assertEqual(copies, {"index.json"} | {"demo/" + x for x in entry["files"]})
        self.assertEqual((self.out / "demo/scripts/check.R").read_bytes(), b"1 + 1\r\n")
        self.assertEqual((self.out / "demo/LICENSE").read_text(), "Test license")

    def test_catalog_disagreement(self):
        f = self.root / ".claude-plugin/marketplace.json"
        f.write_text(f.read_text().replace("0.1.0", "0.2.0"))
        self.build("Catalog pins disagree")

    def test_duplicate_skill(self):
        self.plugin("two")
        self.pins("one", "two")
        self.build("Duplicate skill ID")

    def test_missing_entry(self):
        self.plugin("two", "missing")
        self.pins("one", "two")
        self.build("Missing SKILL.md")

    def test_link(self):
        self.plugin("two", "link")
        self.pins("two")
        self.build("Unsupported skill file")

    def test_no_overwrite(self):
        self.out.mkdir(parents=True)
        self.out = self.out / "kept"
        self.out.write_text("existing output")
        result = subprocess.run([sys.executable, SCRIPT, self.out], cwd=self.root,
                                capture_output=True, text=True)
        self.assertIn("FileExistsError", result.stderr)
        self.assertEqual(self.out.read_text(), "existing output")


if __name__ == "__main__":
    unittest.main()
