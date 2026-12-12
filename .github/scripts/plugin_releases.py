"""Publish missing GitHub Releases for the two catalogs' current plugin tags."""

import argparse
import json
import re
import subprocess
from pathlib import Path


def output(*args):
    return subprocess.check_output(args, text=True).strip()


def catalog(path):
    plugins = json.loads(Path(path).read_text())["plugins"]
    pins = {p["name"]: p["source"]["ref"] for p in plugins}
    if not pins or len(pins) != len(plugins):
        raise ValueError(f"Empty catalog or duplicate names in {path}")
    return pins


def release(name, tag):
    match = re.fullmatch(r"([a-z0-9-]+)-v(\d+\.\d+\.\d+)", tag)
    if not match or match[1] != name or match[2] == "0.0.0":
        raise ValueError(f"Invalid release pin for {name}: {tag}")
    version = match[2]
    ref = f"refs/tags/{tag}"
    subprocess.run(["git", "merge-base", "--is-ancestor", ref, "HEAD"], check=True)
    root = f"{ref}:plugins/{name}"
    files = output("git", "ls-tree", "--name-only", root).splitlines()
    for host in ("codex", "claude", "antigravity"):
        folder = f".{host}-plugin"
        if host == "antigravity" and folder not in files:
            continue
        data = json.loads(output("git", "show", f"{root}/{folder}/plugin.json"))
        if data["name"] != name or data["version"] != version:
            raise ValueError(f"{host} manifest does not match {tag}")

    log = output("git", "show", f"{root}/CHANGELOG.md")
    sections = re.split(r"^## ", log, flags=re.MULTILINE)
    notes, = [s.partition("\n")[2].strip() for s in sections
              if s.startswith(f"[{version}] - ")]
    if not notes:
        raise ValueError(f"Empty release notes for {tag}")
    if not notes.startswith("### "):
        notes = "### Changed\n\n" + notes
    notes += ("\n\n### Verification\n\n"
              "- Both marketplace catalogs agree on the tag. The tagged plugin manifests "
              "match the release name and version.")
    return tag, f"{name} {version}", notes


def pending():
    pins = catalog(".agents/plugins/marketplace.json")
    if pins != catalog(".claude-plugin/marketplace.json"):
        raise ValueError("Catalog pins disagree")
    existing = output("gh", "api", "--paginate", "repos/{owner}/{repo}/releases",
                      "--jq", ".[].tag_name").splitlines()
    return [release(name, tag) for name, tag in pins.items() if tag not in existing]


def publish(tag, title, notes):
    subprocess.run(["gh", "release", "create", tag, "--verify-tag",
                    "--title", title, "--notes-file", "-"], input=notes, text=True, check=True)
    result = json.loads(output("gh", "release", "view", tag, "--json",
                               "tagName,name,body,isDraft,isPrerelease"))
    if (result["tagName"] != tag or result["name"] != title or
            result["body"].strip() != notes or result["isDraft"] or result["isPrerelease"]):
        raise RuntimeError(f"Check the published release for {tag}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publish", action="store_true", help="Create missing releases")
    args = parser.parse_args()
    releases = pending()
    print(f"{len(releases)} missing releases", flush=True)
    for tag, title, notes in releases:
        if args.publish:
            publish(tag, title, notes)
        else:
            print(f"\n{tag}\n{notes}")
