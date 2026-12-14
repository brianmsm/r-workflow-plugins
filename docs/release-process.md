# Release Process

The release process is intentionally lightweight. The released plugins in the [plugin map](../README.md) have independently versioned, tag-pinned entries in both catalogs. Actual published versions are determined by each remote `source.ref`, not by local manifests alone.

Each plugin is versioned independently. Public tags should follow:

```text
<plugin-name>-v<semver>
```

For example:

```text
quarto-publishing-v0.1.0
```

The **published** `.agents/plugins/marketplace.json` and `.claude-plugin/marketplace.json` currently point to Git subdirectory sources pinned to plugin-specific release tags. A temporary local-path catalog is suitable for developer testing, but it must not replace the published tag pin. Merely adding the checkout as a marketplace does not override the catalog's remote tag-pinned source.

Claude Code marketplaces live in `.claude-plugin/marketplace.json`. Keep the marketplace as a catalog and avoid declaring per-plugin `version` fields there unless there is a deliberate release-channel reason. For plugins with Claude support, `plugins/<plugin-name>/.claude-plugin/plugin.json` is the Claude-side source of truth for that plugin's release version.

## Version Field Policy

Use the same versioning policy for every plugin:

- During the initial scaffold, set `.codex-plugin/plugin.json` to `0.0.0`.
- Do not create a public tag for scaffold-only `0.0.0` plugin states.
- For the first usable release, update `plugin.json` to `0.1.0` in the release commit.
- Tag the first usable release as `<plugin-name>-v0.1.0`.
- For patch releases, update `plugin.json` to the released patch version, for example `0.1.1`, and tag `<plugin-name>-v0.1.1`.
- During later feature development, keep `plugin.json` at the latest released version until the next release commit.
- Track unreleased work in the plugin `CHANGELOG.md` under `## [Unreleased]`.
- When the next release is ready, move the relevant changelog entries from `Unreleased` to the new version section, update `plugin.json`, and create the plugin-specific tag.
- For plugins with Claude support, update `plugins/<plugin-name>/.claude-plugin/plugin.json` to the same released plugin version and avoid duplicating that version in the root Claude marketplace.
- For plugins with a native Antigravity adapter, update `plugins/<plugin-name>/.antigravity-plugin/plugin.json` to that same version and validate it with the target CLI. Its existence does not migrate other manifest formats.

Avoid pre-release versions such as `0.2.0-alpha.0` unless the project intentionally wants to publish and support a pre-release build.

Example cycle:

```text
Phase 0 scaffold:
  plugin.json: 0.0.0
  public tag: none

Phase 1 usable release:
  plugin.json: 0.1.0
  tag: quarto-publishing-v0.1.0

Patch release:
  plugin.json: 0.1.1
  tag: quarto-publishing-v0.1.1

Development toward 0.2.0:
  plugin.json: 0.1.1
  changelog: ## [Unreleased]

Release 0.2.0:
  plugin.json: 0.2.0
  tag: quarto-publishing-v0.2.0
```

Recommended changelog shape:

```markdown
## [Unreleased]

### Added

- Initial split of multiformat compatibility guidance.
- Draft migration workflow from R Markdown to Quarto.

## [0.1.0]

- First functional release.
```

## Release Sequence

Keep unreleased work under `CHANGELOG.md` → `[Unreleased]`, without changing the released `version` fields or published marketplace pins. A normal commit on `main` is **not** a plugin release.

Before releasing a plugin:

- update the plugin `CHANGELOG.md`;
- update `.codex-plugin/plugin.json`;
- review any agent-specific manifests and marketplaces;
- verify that the standalone plugin payload includes the MIT license and copyright notice;
- validate included skills and check the Antigravity URL in each affected README and the [setup guide](agent-setup.md#antigravity-cli) against the intended tag;
- create the plugin-specific Git tag at the commit containing the validated release manifests and changelog.

After creating a plugin release tag:

- push the release commit and tag to the remote and verify that the referenced tag exists both locally and on the remote;
- only after that, add or update the entries in `.agents/plugins/marketplace.json` and `.claude-plugin/marketplace.json` with `source.ref` pinned to `<plugin-name>-v<semver>`, then commit and push the catalog change;
- keep plugin release versions in plugin manifests, not duplicated as marketplace `version` fields, unless there is a deliberate release-channel reason.

**Atomic publication alternative:** when the remote supports `git push --atomic`, a local catalog commit can follow the independently tagged release commits and **branch plus new tags** can be pushed together atomically. Verify remote branch and peeled tag targets first; on failure, do not advertise the catalog pin as public. Otherwise use the two-phase remote-tag-first sequence above. The catalog commit must never move the release tags.

Do not move or reuse release tags to point to a newer development commit. The catalog commit that advances `source.ref` can follow the plugin-tagged commit, as already done for `quarto-publishing-v0.2.2`. Consumers must refresh their catalog/installation according to their agent runtime to receive an updated pin; modifying `main` alone does not publish a new plugin version.

## GitHub Releases

Publish one GitHub Release per plugin version after the tag and both marketplace pins are available. Record user-facing changes and any relevant validation results in that plugin's versioned changelog before tagging. Use a heading such as `## [0.2.1] - 2026-12-12`. Keep historical notes intact.

The [release workflow](../.github/workflows/plugin-releases.yml) runs when either catalog changes on `main`. This covers atomic batches because [GitHub omits individual tag events for pushes of more than three tags](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#push). A standalone tag waits for its catalog update.

The [publisher](../.github/scripts/plugin_releases.py) checks that the catalogs agree and validates all missing releases before creating any. It reads each plugin's manifests and version section from its tagged commit. It verifies each new public release against the expected tag, title and notes. Its verification note covers metadata only. Record numerical or behavioral claims only for checks actually run.

For a local preview, fetch tags and run `python3 .github/scripts/plugin_releases.py` from the repository root with GitHub CLI authenticated. To recover after a partial publication, dispatch **Publish plugin releases** on `main` or run the same command with `--publish` from updated `main`. Existing releases, including drafts, are skipped. Inspect any draft or mismatch manually. Confirm each current tag has a public release in [GitHub Releases](https://github.com/brianmsm/r-workflow-plugins/releases) and that both catalogs still point to the verified tags. The repository-wide Latest badge represents just one plugin.

## OpenCode skills catalog

The [catalog workflow](../.github/workflows/skills-catalog.yml) builds a Pages artifact on changes to either marketplace or the build tooling on `main`. The [generator](../.github/scripts/skills_catalog.py) uses the same tag checks as the release publisher and reads skill blobs directly from Git. Each skill includes its plugin license and uses the plugin version for cache refresh. Changes to a released skill therefore require a new plugin version and updated pins.

To preview from a checkout with all release tags, run these commands from the repository root.

```sh
python3 tests/test_skills_catalog.py
preview=$(mktemp -d)
python3 .github/scripts/skills_catalog.py "$preview/skills"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$preview"
```

Use `http://127.0.0.1:8000/skills/` in a temporary OpenCode profile. Confirm the discovered IDs and check a reference and a script against their tagged files. Stop the server after verification.

Deployment is opt-in. The workflow publishes a complete Pages site containing only the `skills/` directory. Before enabling it, confirm that this repository has no other site to preserve. Choose GitHub Actions as the Pages source, set the repository variable `PUBLISH_SKILLS_PAGES` to `true`, and run the workflow on `main`. Verify `skills/index.json` and its files under the deployed site URL before advertising that URL. Building the artifact alone leaves the site unchanged.
