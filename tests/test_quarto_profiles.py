"""Replay the documented public profile in a disposable Quarto project."""

import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest


REFERENCE = (
    Path(__file__).resolve().parents[1]
    / "plugins/quarto-publishing/skills/quarto-project-configuration"
    / "references/quarto-project-configuration.md"
)


class ProfileTest(unittest.TestCase):
    def test_public_inputs_and_resources(self):
        block = re.search(
            r"^```yaml\n# _quarto-public\.yml\n(.*?)^```$",
            REFERENCE.read_text(encoding="utf-8"),
            re.MULTILINE | re.DOTALL,
        )
        self.assertIsNotNone(block, "Missing public profile example")
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            env = dict(os.environ, XDG_CACHE_HOME=str(root / "cache"))
            env.pop("QUARTO_PROFILE", None)

            def selected(*args):
                result = subprocess.run(
                    ["quarto", "inspect", *args],
                    cwd=root, env=env, check=True, text=True, stdout=subprocess.PIPE,
                )
                files = json.loads(result.stdout)["files"]
                return {
                    key: sorted(Path(p).name for p in files[key])
                    for key in ("input", "resources")
                }

            shared = ["index.qmd", "internal.qmd"]
            for name in shared:
                (root / name).write_text("# Test\n", encoding="utf-8")
            resources = ["internal.csv", "public.csv"]
            (root / "data").mkdir()
            for name in resources:
                (root / "data" / name).write_text("value\n1\n", encoding="utf-8")
            (root / "_quarto.yml").write_text(
                "project:\n  type: default\n  output-dir: build\n"
                "  render: [index.qmd, internal.qmd]\n"
                '  resources: ["data/*.csv"]\n',
                encoding="utf-8",
            )
            (root / "_quarto-public.yml").write_text(block[1], encoding="utf-8")
            self.assertEqual(
                selected("--profile", "public"),
                {"input": ["index.qmd"], "resources": ["public.csv"]},
            )
            self.assertEqual(selected(), {"input": shared, "resources": resources})


if __name__ == "__main__":
    unittest.main()
