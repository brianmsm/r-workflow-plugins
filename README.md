# r-workflow-plugins

`r-workflow-plugins` is a monorepo of portable plugins for AI agents working on R-centered analytical and research workflows. Its broader scope covers programming, applied analysis, psychometrics, simulation, package development, and reproducible publishing.

The repository is **plugin-oriented, not a package of R functions or an agent framework**. A plugin is the independently distributed and versioned unit; a skill is a focused, reusable unit of agent instruction. Shared skills and references should stay portable across agent runtimes where practical, with thin runtime-specific distribution metadata.

## Plugin Map

The [source map](docs/roadmap.md) covers 33 skills in this checkout. The Codex and Claude Code marketplaces pin each plugin to its own release tag. The published versions include 32 skills.

| Plugin | Scope | Skills in source | Published |
| --- | --- | ---: | --- |
| [`r-analytic-core`](plugins/r-analytic-core/) | Interactive research and teaching code, review and verification | 1 | v0.2.0 |
| [`r-data-wrangling`](plugins/r-data-wrangling/) | Import, types, audit, transformations and integration | 3 | v0.2.0 |
| [`r-applied-analysis`](plugins/r-applied-analysis/) | Descriptives, categorical and continuous regression, survey, missing data and mixed models | 5 | v0.2.0 |
| [`r-psychometrics`](plugins/r-psychometrics/) | Items, reliability, EFA, CFA/SEM, group invariance and unidimensional IRT | 5 | v0.3.0 |
| [`r-simulation-methods`](plugins/r-simulation-methods/) | Synthetic data, power, precision, study design and Monte Carlo execution | 4 | v0.2.0 |
| [`r-research-projects`](plugins/r-research-projects/) | Optional project setup, analysis planning and reproducible handoff | 3 | v0.1.0 |
| [`r-research-outputs`](plugins/r-research-outputs/) | Statistical figures and tables for requested deliverables | 2 | v0.1.0 |
| [`r-meta-analysis`](plugins/r-meta-analysis/) | Independent and nested study effects | 1 | v0.1.0 |
| [`r-package-development`](plugins/r-package-development/) | Package engineering, checks and release preparation | 1 | v0.1.0 |
| [`rmarkdown-workflows`](plugins/rmarkdown-workflows/) | Classic R Markdown maintenance and rendering | 1 | v0.1.0 |
| [`quarto-publishing`](plugins/quarto-publishing/) | Authoring, report and slide design, configuration, computation and render checks | 6 | v0.2.8 |
| [`quarto-bento`](plugins/quarto-bento/) | Bento application workflow, composition and recovery | 1 | v0.2.3 |

See the [architecture](docs/architecture.md) for boundaries, and the [Research Methods EPIC integration evidence](docs/research-methods-integration-evidence.md) for the historical candidate review. The [release evidence](docs/research-methods-release-evidence.md) records native-host findings, corrections and the bounded support of the first releases.

## Starting a study

In the development checkout, ask “Help me start an R research project” or invoke [`r-research-init`](plugins/r-research-projects/skills/r-research-init/SKILL.md) where supported. Choose guided work, efficient code, results only or custom settings. The agent can save a readable study brief and remember project or personal preferences. You can also [ask agents to use R Analytic Core](plugins/r-research-projects/README.md#choose-where-to-use-r-analytic-core) in one study or across projects, or go straight to an analysis. The setup skill is pending release.

## Installation

Choose your host below. The examples install `r-psychometrics`. For another plugin, use its name and published version from the [plugin map](#plugin-map). See [Agent setup](docs/agent-setup.md) for updates, verification and additional installation options.

### Codex and Claude Code

Register the marketplace once with your CLI, then install the plugins you want.

```sh
# Codex
codex plugin marketplace add brianmsm/r-workflow-plugins
codex plugin add r-psychometrics@r-workflow-plugins
```

```sh
# Claude Code
claude plugin marketplace add brianmsm/r-workflow-plugins
claude plugin install r-psychometrics@r-workflow-plugins
```

### Antigravity CLI

For Google agents, use Antigravity CLI. Install any of the twelve plugins directly from its tagged GitHub directory.

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-psychometrics-v0.3.0/plugins/r-psychometrics
agy plugin list --json
```

See [Antigravity setup](docs/agent-setup.md#antigravity-cli) for the other plugin URLs and how the CLI handles native and converted plugins.

### Other supported workflows

- [Oh My Pi, GitHub Copilot CLI and Grok Build](docs/agent-setup.md#oh-my-pi-github-copilot-cli-and-grok-build) can install individual releases through the same marketplace as Claude Code.
- [Pi](docs/agent-setup.md#pi) loads a single plugin or all skills from a local checkout.
- [OpenCode](docs/agent-setup.md#opencode) discovers skills from a directory or a generated HTTP catalog.

## Repository Layout

- `plugins/<plugin-name>/`: self-contained, independently versioned plugins.
- `plugins/<plugin-name>/skills/<skill-name>/SKILL.md`: focused agent instructions, with optional `references/`, `scripts/`, `assets/`, and agent metadata.
- `.agents/plugins/marketplace.json`: Codex public catalog.
- `.claude-plugin/marketplace.json`: shared marketplace for Claude Code, Oh My Pi, Copilot CLI and Grok Build.
- `package.json`: Pi skill discovery for a full checkout.
- `docs/`: repository-wide [architecture](docs/architecture.md), [roadmap](docs/roadmap.md), [naming conventions](docs/naming-conventions.md), [release policy](docs/release-process.md), and [agent setup](docs/agent-setup.md).
- `AGENTS.md`: instructions for agents contributing to this repository.

The published marketplace entries point to **plugin-specific Git release tags**, not to in-progress changes on `main`. Work-in-progress changes belong in the relevant plugin's `CHANGELOG.md` under `Unreleased` until a new release is ready. See [release process](docs/release-process.md).

For `quarto-publishing` specifically, its own [architecture](plugins/quarto-publishing/docs/architecture.md) describes the mature target and its [roadmap](plugins/quarto-publishing/docs/roadmap.md) describes incremental delivery. The global roadmap is not a substitute for either.
