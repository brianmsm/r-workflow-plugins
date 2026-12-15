# R Workflow Plugins

Give your coding agent guidance for writing R scripts, analyzing data and publishing results. Start with **R Analytic Core** for readable, interactive code. Add the [plugins](#plugin-map) that match your work.

## Installation

Copy this request into your agent. Replace the plugin names if you need a different combination.

```text
Install r-analytic-core and r-research-projects from GitHub repo
brianmsm/r-workflow-plugins for this app. Add the marketplace if missing.
For apps without that marketplace, follow docs/agent-setup.md in the repo.
Verify both plugins and preview Core setup for this project without editing it.
```

Prefer the terminal? Pick your app below. Skip marketplace registration if already registered.

<details>
<summary>Codex</summary>

```sh
codex plugin marketplace add brianmsm/r-workflow-plugins
codex plugin add r-analytic-core@r-workflow-plugins
codex plugin add r-research-projects@r-workflow-plugins
codex plugin list
```

</details>

<details>
<summary>Claude Code</summary>

```sh
claude plugin marketplace add brianmsm/r-workflow-plugins
claude plugin install r-analytic-core@r-workflow-plugins
claude plugin install r-research-projects@r-workflow-plugins
claude plugin list
```

</details>

<details>
<summary>Antigravity CLI</summary>

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-analytic-core-v0.2.0/plugins/r-analytic-core
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-research-projects-v0.1.0/plugins/r-research-projects
agy plugin list --json
```

</details>

See the [setup guide](docs/agent-setup.md) for other apps, updates and verification.

## Starting a study

Open a fresh session and try “Help me plan an R study of workshop attendance and final grades.” For an existing script, try “Use R Analytic Core to simplify this script and verify the results.”

**In development** · [`r-research-init`](plugins/r-research-projects/README.md#start-or-adjust-a-project) can save a study brief, adapt your working style and [configure Core](docs/agent-setup.md#choose-where-to-use-core). The published research plugin includes planning and handoff. The setup skill is pending release.

## Plugin map

| I want to… | Plugin | Release |
| --- | --- | --- |
| Write or review analytical and teaching code | [`r-analytic-core`](plugins/r-analytic-core/) | v0.2.0 |
| Plan a study or hand it over for reproduction | [`r-research-projects`](plugins/r-research-projects/) | v0.1.0 |
| Import, audit, transform or combine data | [`r-data-wrangling`](plugins/r-data-wrangling/) | v0.2.0 |
| Analyze surveys, missing data, regression or mixed models | [`r-applied-analysis`](plugins/r-applied-analysis/) | v0.2.0 |
| Assess reliability, EFA, CFA/SEM, invariance or IRT | [`r-psychometrics`](plugins/r-psychometrics/) | v0.3.0 |
| Simulate data, plan power or run Monte Carlo studies | [`r-simulation-methods`](plugins/r-simulation-methods/) | v0.2.0 |
| Synthesize independent or nested effects | [`r-meta-analysis`](plugins/r-meta-analysis/) | v0.1.0 |
| Create statistical figures and tables | [`r-research-outputs`](plugins/r-research-outputs/) | v0.1.0 |
| Write reports and slides with Quarto | [`quarto-publishing`](plugins/quarto-publishing/) | v0.2.8 |
| Build a Bento application | [`quarto-bento`](plugins/quarto-bento/) | v0.2.3 |
| Maintain or render R Markdown documents | [`rmarkdown-workflows`](plugins/rmarkdown-workflows/) | v0.1.0 |
| Develop, check or release an R package | [`r-package-development`](plugins/r-package-development/) | v0.1.0 |

Each plugin has its own release tag. The catalogs publish 32 skills across 12 plugins. The [source map](docs/roadmap.md) includes one additional skill in development.

[Architecture](docs/architecture.md) · [Contributing](AGENTS.md) · [Release process](docs/release-process.md) · [Integration tests](docs/research-methods-integration-evidence.md) · [Release evidence](docs/research-methods-release-evidence.md)
