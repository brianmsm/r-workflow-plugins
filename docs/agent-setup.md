# Agent Setup

Plugins contain shared `skills/<skill>/SKILL.md` instructions and only the adapters required by their supported hosts. Versions and tag pins are authoritative in plugin manifests and the public catalogs; see the [plugin map](../README.md) and [release process](release-process.md).

Choose a setup for [Codex](#codex), [Claude Code](#claude-code), [Antigravity CLI](#antigravity-cli), [Oh My Pi](#oh-my-pi), [GitHub Copilot CLI](#github-copilot-cli), [Grok Build](#grok-build), [Pi](#pi) or [OpenCode](#opencode). Existing [Gemini CLI](#gemini-cli) installations can still load individual skills.

## Pick an installation

For the full set, use the [published catalog](../README.md#plugin-map) as a checklist. Register the marketplace once where supported, then install each missing plugin for the selected app. For the minimal set, choose `r-analytic-core` and `r-research-projects`. For a guided choice, start with the study goal, planned analyses and deliverables. Reuse answers already given. Recommend only plugins with a concrete role and confirm the selection.

The commands below illustrate individual plugins. Use the same method for the rest. Check the installed versions and which skills a new session can actually see. Report disabled, unavailable or incompatible entries separately. Keep existing preferences and avoid duplicate sources. R packages are separate dependencies.

## Updates

If installed versions match the published tags, skip the update. A marketplace refresh can change what's available. Verify the installed versions separately and leave new plugins optional.

- **Codex.** Use the [marketplace commands](https://developers.openai.com/codex/cli/reference/) below to refresh the catalog and check the plugin list. Use the client's update action for any stale installation.
- **Claude Code.** [Automatic updates](https://code.claude.com/docs/en/plugins/install) depend on the marketplace setting. Third-party marketplaces added through the CLI default to off. Check the Marketplaces tab in `/plugin`. To update one installed plugin manually after a refresh, use `claude plugin update r-psychometrics@r-workflow-plugins` with its name.
- **Antigravity CLI.** For a [tagged directory](#antigravity-cli), use the new release URL and verify the installed version.
- **Other clients.** Follow the original installation method. A linked checkout, a copied skill and a marketplace installation can follow different versions.

## Choose where to use Core

Installing `r-analytic-core` makes its skill available. To try it once, ask “Use R Analytic Core to review this script.” For ongoing use, ask the agent to preview the [Core instruction](../plugins/r-research-projects/skills/r-research-init/references/project-files.md#activate-core) in the file your app reads. Check the change in a fresh session. The [guided setup skill](../plugins/r-research-projects/README.md#start-or-adjust-a-project) ships with `r-research-projects`.

**For one project**, start with the app you are using. Name other apps if they should also pick up the rule. For example, “Use Core in this project with Codex and Claude Code. Keep all other instructions as they are.”

| App | Project instructions | Personal instructions across projects |
| --- | --- | --- |
| [Codex](https://developers.openai.com/codex/guides/agents-md) | `AGENTS.md`. A nonempty `AGENTS.override.md` wins in the same directory. | `$CODEX_HOME/AGENTS.md`, normally `~/.codex/AGENTS.md`, with the same override rule. |
| [Claude Code](https://code.claude.com/docs/en/memory) | Usually `CLAUDE.md` when present. Check `/memory` for direct or imported `AGENTS.md` instructions. | `~/.claude/CLAUDE.md` or a separate `~/.claude/rules/r-analytic-core.md`. |
| [Antigravity CLI](https://antigravity.google/docs/rules/) | Both `AGENTS.md` and `GEMINI.md` can apply. Use the rule once. | Check both names under `~/.gemini/` and `~/.gemini/config/`. A separate file under `~/.gemini/config/rules/` needs a YAML header with `trigger: always_on`. |
| [Gemini CLI](https://geminicli.com/docs/cli/gemini-md/) | Normally `GEMINI.md`. Check `context.fileName` for custom names. | Normally `~/.gemini/GEMINI.md`. Antigravity can also load it. |

If all three project files exist, Codex and Antigravity can share the rule in `AGENTS.md`. For Claude Code, add just the rule to `CLAUDE.md` if needed. Importing `@AGENTS.md` there shares **all** its instructions. Skip the import if Claude already loads both files.

**For personal use**, check the resolved paths. Two app-specific filenames can be links to the same file. A change there reaches every reader. For an exclusive preference, use an independent file the app already supports or keep the rule at project scope. Leave existing links intact.

## Codex

For the minimal installation, register the catalog once and refresh it before installing new releases.

```sh
codex plugin marketplace add brianmsm/r-workflow-plugins
codex plugin marketplace upgrade r-workflow-plugins
codex plugin add r-analytic-core@r-workflow-plugins
codex plugin add r-research-projects@r-workflow-plugins
codex plugin list
```

Skip registration if that marketplace already exists. Plugin skills are exposed through native discovery; an explicit request can name the qualified skill, such as `$r-analytic-core:r-analytic-coding-principles`. For guided setup, use `$r-research-projects:r-research-init` or `$quarto-publishing:quarto-report-init`. For a standalone skill, use its short name, such as `$quarto-report-init`. Natural-language selection depends on the client and model. The Codex adapter is `.codex-plugin/plugin.json`; the catalog is `.agents/plugins/marketplace.json`.

The catalog uses Git subdirectories pinned to independent plugin tags. Adding a working clone as a marketplace does not override those source pins. Use a separate temporary local-path catalog for development, never change public pins to test a working tree.

Reference: [OpenAI plugin documentation](https://developers.openai.com/codex/plugins/).

## Claude Code

For the minimal installation, reuse the existing marketplace or register it once.

```sh
claude plugin marketplace add brianmsm/r-workflow-plugins
claude plugin marketplace update r-workflow-plugins
claude plugin install --scope user r-analytic-core@r-workflow-plugins
claude plugin install --scope user r-research-projects@r-workflow-plugins
claude plugin list --json
```

Use a fresh session after installation. Try `/r-analytic-core:r-analytic-coding-principles`. For source-only development, `claude --plugin-dir ./plugins/r-psychometrics` loads that directory for the current session without installing it globally.

The adapter is `.claude-plugin/plugin.json`; the catalog is `.claude-plugin/marketplace.json`. The pinned source ref determines the fetched code; the plugin manifest records its displayed version. Do not duplicate plugin versions at marketplace level.

If the shell command is a custom version-manager wrapper, inspect it before automated testing. Use the already installed binary directly when merely requesting help must not change a global version choice. Installing plugins does not require installing or updating the agent binary.

Reference: [Claude Code marketplaces](https://code.claude.com/docs/en/plugin-marketplaces).

## Antigravity CLI

Use Antigravity CLI for new Google setups. Copy the link address for a tagged directory into `agy plugin install`. This example installs psychometrics and lists its version and enabled skills.

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-psychometrics-v0.3.1/plugins/r-psychometrics
agy plugin list --json
```

| Plugin | Tagged GitHub directory |
| --- | --- |
| `quarto-bento` | [quarto-bento-v0.2.3](https://github.com/brianmsm/r-workflow-plugins/tree/quarto-bento-v0.2.3/plugins/quarto-bento) |
| `quarto-publishing` | [quarto-publishing-v0.3.0](https://github.com/brianmsm/r-workflow-plugins/tree/quarto-publishing-v0.3.0/plugins/quarto-publishing) |
| `r-analytic-core` | [r-analytic-core-v0.3.0](https://github.com/brianmsm/r-workflow-plugins/tree/r-analytic-core-v0.3.0/plugins/r-analytic-core) |
| `r-applied-analysis` | [r-applied-analysis-v0.2.1](https://github.com/brianmsm/r-workflow-plugins/tree/r-applied-analysis-v0.2.1/plugins/r-applied-analysis) |
| `r-data-wrangling` | [r-data-wrangling-v0.3.0](https://github.com/brianmsm/r-workflow-plugins/tree/r-data-wrangling-v0.3.0/plugins/r-data-wrangling) |
| `r-meta-analysis` | [r-meta-analysis-v0.1.1](https://github.com/brianmsm/r-workflow-plugins/tree/r-meta-analysis-v0.1.1/plugins/r-meta-analysis) |
| `r-package-development` | [r-package-development-v0.1.0](https://github.com/brianmsm/r-workflow-plugins/tree/r-package-development-v0.1.0/plugins/r-package-development) |
| `r-psychometrics` | [r-psychometrics-v0.3.1](https://github.com/brianmsm/r-workflow-plugins/tree/r-psychometrics-v0.3.1/plugins/r-psychometrics) |
| `r-research-outputs` | [r-research-outputs-v0.1.1](https://github.com/brianmsm/r-workflow-plugins/tree/r-research-outputs-v0.1.1/plugins/r-research-outputs) |
| `r-research-projects` | [r-research-projects-v0.2.0](https://github.com/brianmsm/r-workflow-plugins/tree/r-research-projects-v0.2.0/plugins/r-research-projects) |
| `r-simulation-methods` | [r-simulation-methods-v0.2.1](https://github.com/brianmsm/r-workflow-plugins/tree/r-simulation-methods-v0.2.1/plugins/r-simulation-methods) |
| `rmarkdown-workflows` | [rmarkdown-workflows-v0.1.0](https://github.com/brianmsm/r-workflow-plugins/tree/rmarkdown-workflows-v0.1.0/plugins/rmarkdown-workflows) |

The CLI reads native `.antigravity-plugin/plugin.json` manifests for data wrangling, applied analysis, psychometrics, simulation, meta-analysis and research outputs. It converts the other six from their Claude Code manifests during installation. A strict check of an unconverted Claude directory can fail before conversion. Use the installed inventory to verify the result. The repository name is not a registered Antigravity marketplace alias.

To update one plugin, install its new tagged URL and check the version. Invoke a packaged skill with its plugin name, for example `/r-applied-analysis:r-survey-analysis`. For an offline install from a clone with tags, extract only the chosen plugin into a fresh directory.

```sh
stage=$(mktemp -d)
git archive r-psychometrics-v0.3.1 plugins/r-psychometrics | tar -x -C "$stage"
agy plugin install "$stage/plugins/r-psychometrics"
agy plugin list --json
```

See [Antigravity plugin installation](https://antigravity.google/docs/marketplace/) and [plugin authoring](https://antigravity.google/docs/build-plugins/). The checks here cover the CLI. IDE discovery can differ.

## Oh My Pi, GitHub Copilot CLI and Grok Build

These clients can use the existing GitHub marketplace. Pick one block, skip registration if already configured, and review the source before confirming installation. Change the plugin name before `@` to select another release from the catalog.

### Oh My Pi

```sh
omp plugin marketplace add brianmsm/r-workflow-plugins
omp plugin install r-psychometrics@r-workflow-plugins
omp plugin list --json
```

Use `omp render-system` in a clean project to check which skills the agent sees. Its output can include private project instructions. See the [OMP plugin manager](https://github.com/can1357/oh-my-pi/blob/main/docs/plugin-manager-installer-plumbing.md).

### GitHub Copilot CLI

```sh
copilot plugin marketplace add brianmsm/r-workflow-plugins
copilot plugin install r-psychometrics@r-workflow-plugins
copilot plugin list
copilot skill list
```

See the [Copilot CLI plugin reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference).

### Grok Build

```sh
grok plugin marketplace add brianmsm/r-workflow-plugins
grok plugin install r-psychometrics@r-workflow-plugins
grok plugin details r-psychometrics
```

Use `grok inspect --json` locally to check discovery. The output may include project configuration.

## Pi

From a trusted checkout, choose **one** installation scope. This command loads one plugin.

```sh
pi install ./plugins/r-psychometrics
```

To load all skills, run this from a checkout containing the root [Pi manifest](../package.json).

```sh
pi install .
pi list
```

Pi keeps local packages linked to their source directories. Keep the checkout available. Run `/reload` after updating it and try `/skill:r-cfa-sem`. The whole set follows one repository revision. For independently pinned installs, use separate directories extracted from the relevant tags. Avoid installing the same skill twice. See [Pi packages](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/packages.md).

## OpenCode

In OpenCode 2, add a directory to the existing `skills` array in the global `opencode.json`. Replace the example with an absolute path to a trusted checkout. A directory ending in `plugins/r-psychometrics/skills` limits discovery to that plugin.

```json
{
  "skills": ["/absolute/path/to/r-workflow-plugins/plugins"]
}
```

For a hosted setup, use the base URL of a [generated catalog](release-process.md#opencode-skills-catalog) in the same array. Confirm that the URL serves `index.json` and the listed files first. The URL must end in the directory containing the index. Use one source per skill ID.

HTTP installs include the skill's own references, scripts, assets and license. Links to developer tests and validation records outside the skill directory require the matching tagged checkout.

Allow discovery to finish before checking `GET /api/skill` in the active instance. Check a reference and a bundled script using the skill's local directory. The experimental file endpoint can return 404 even when the local resources are readable. See [OpenCode skill sources](https://opencode.ai/docs/skills/) and the [API](https://opencode.ai/docs/build/api).

## Gemini CLI

For existing Gemini CLI installations, the compatibility path is to install each plugin's skills directory from a trusted checkout. For new setups or migration, use [Antigravity CLI](#antigravity-cli) and Google's [migration guide](https://antigravity.google/docs/cli/gcli-migration/).

```sh
gemini skills install ./plugins/r-psychometrics/skills
gemini skills list
```

Repeat for each desired plugin. The top-level `plugins/` directory is too high for this installer. Gemini copies individual skill folders, including their resources. This repository does not ship a native `gemini-extension.json`. See [Gemini CLI skills](https://geminicli.com/docs/cli/skills/).

## Verification Boundaries

Check discovery, actual skill/reference reads and output behavior separately. Keep test workspaces and raw transcripts out of public releases; never bundle credentials or private user configuration. See [release evidence](research-methods-release-evidence.md) for the sampled native-host coverage and remaining limits.
