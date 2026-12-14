"""Build the OpenCode HTTP catalog from released plugin trees."""

import argparse
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from plugin_releases import catalog, release


def tagged_skills(name, tag):
    # Reuse the release publisher's name, ancestry, manifest and changelog checks.
    release(name, tag)
    tree = f"refs/tags/{tag}:plugins/{name}"
    records = subprocess.check_output(
        ["git", "ls-tree", "-rz", tree, "skills", "LICENSE"]
    )
    skills = {}
    license_oid = None
    for record in records.split(b"\0")[:-1]:
        meta, path = record.decode().split("\t", 1)
        mode, kind, oid = meta.split()
        if path == "LICENSE" and mode == "100644":
            license_oid = oid
            continue
        parts = path.removeprefix("skills/").split("/")
        if (kind != "blob" or mode not in {"100644", "100755"}
                or len(parts) < 2 or not re.fullmatch(r"[a-z0-9-]+", parts[0])
                or any(not re.fullmatch(r"[\w-][\w.-]*", p) for p in parts[1:])):
            raise ValueError(f"Unsupported skill file in {tag}: {path}")
        skills.setdefault(parts[0], {})["/".join(parts[1:])] = oid
    if not skills or not license_oid:
        raise ValueError(f"Missing skills or license in {tag}")
    for skill, files in skills.items():
        if "SKILL.md" not in files:
            raise ValueError(f"Missing SKILL.md in {tag}/{skill}")
        # HTTP clients download individual skills outside the plugin package.
        if files.setdefault("LICENSE", license_oid) != license_oid:
            raise ValueError(f"Conflicting license in {tag}/{skill}")
    return skills


def build(destination):
    pins = catalog(".agents/plugins/marketplace.json")
    if pins != catalog(".claude-plugin/marketplace.json"):
        raise ValueError("Catalog pins disagree")
    if destination.exists():
        raise FileExistsError(f"Choose a new directory: {destination}")

    destination.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=destination.parent) as tmp:
        root = Path(tmp) / "skills"
        entries = {}
        for name, tag in sorted(pins.items()):
            for skill, files in tagged_skills(name, tag).items():
                if skill in entries:
                    raise ValueError(f"Duplicate skill ID: {skill}")
                for relative, oid in files.items():
                    target = root / skill / relative
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(subprocess.check_output(["git", "cat-file", "blob", oid]))
                entries[skill] = {
                    "name": skill,
                    "version": tag.removeprefix(f"{name}-v"),
                    "files": sorted(files),
                }
        index = {"skills": [entries[key] for key in sorted(entries)]}
        (root / "index.json").write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")
        root.rename(destination)
    return index


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="New directory for index.json and skill folders")
    result = build(parser.parse_args().destination)
    print(f"Built {len(result['skills'])} skills")
