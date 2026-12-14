# r-workflow-plugins

`r-workflow-plugins` is a monorepo of portable plugins for AI agents working on R-centered analytical and research workflows. Its broader scope covers programming, applied analysis, psychometrics, simulation, package development, and reproducible publishing.

The repository is **plugin-oriented, not a package of R functions or an agent framework**. A plugin is the independently distributed and versioned unit; a skill is a focused, reusable unit of agent instruction. Shared skills and references should stay portable across agent runtimes where practical, with thin runtime-specific distribution metadata.

## Plugin Map

The Codex and Claude Code marketplaces pin each plugin to its own release tag. The [source map](docs/roadmap.md) describes the boundaries between all 32 skills.

| Plugin | Scope | Skills | Published |
| --- | --- | ---: | --- |
| [`r-analytic-core`](plugins/r-analytic-core/) | Interactive research and teaching code, review and verification | 1 | v0.2.0 |
| [`r-data-wrangling`](plugins/r-data-wrangling/) | Import, types, audit, transformations and integration | 3 | v0.2.0 |
| [`r-applied-analysis`](plugins/r-applied-analysis/) | Descriptives, categorical and continuous regression, survey, missing data and mixed models | 5 | v0.2.0 |
| [`r-psychometrics`](plugins/r-psychometrics/) | Items, reliability, EFA, CFA/SEM, group invariance and unidimensional IRT | 5 | v0.3.0 |
| [`r-simulation-methods`](plugins/r-simulation-methods/) | Synthetic data, power, precision, study design and Monte Carlo execution | 4 | v0.2.0 |
| [`r-research-projects`](plugins/r-research-projects/) | Analysis planning and reproducible project handoff | 2 | v0.1.0 |
| [`r-research-outputs`](plugins/r-research-outputs/) | Statistical figures and tables for requested deliverables | 2 | v0.1.0 |
| [`r-meta-analysis`](plugins/r-meta-analysis/) | Independent and nested study effects | 1 | v0.1.0 |
| [`r-package-development`](plugins/r-package-development/) | Package engineering, checks and release preparation | 1 | v0.1.0 |
| [`rmarkdown-workflows`](plugins/rmarkdown-workflows/) | Classic R Markdown maintenance and rendering | 1 | v0.1.0 |
| [`quarto-publishing`](plugins/quarto-publishing/) | Authoring, report and slide design, configuration, computation and render checks | 6 | v0.2.8 |
| [`quarto-bento`](plugins/quarto-bento/) | Bento application workflow, composition and recovery | 1 | v0.2.3 |

See the [architecture](docs/architecture.md) for boundaries, and the [Research Methods EPIC integration evidence](docs/research-methods-integration-evidence.md) for the historical candidate review. The [release evidence](docs/research-methods-release-evidence.md) records native-host findings, corrections and the bounded support of the first releases.

## Installation

### Codex

Register the public marketplace:

```bash
codex plugin marketplace add brianmsm/r-workflow-plugins
```

The twelve tagged plugins in the map are available from the catalog. Install the R coding plugin with `codex plugin add r-analytic-core@r-workflow-plugins` (after registering the marketplace), or use the plugin directory. Its skill can be invoked as `$r-analytic-coding-principles`; a natural-language alternative is “Use the research-first R coding style” followed by the task. Natural-language activation is not guaranteed.

### Claude Code

```bash
claude plugin marketplace add brianmsm/r-workflow-plugins
claude plugin install quarto-publishing@r-workflow-plugins
claude plugin install r-analytic-core@r-workflow-plugins
```

Plugin skills are namespaced, e.g. `/quarto-publishing:quarto-render-troubleshooting` or `/r-analytic-core:r-analytic-coding-principles`.

### Antigravity CLI

Six plugins include native Antigravity manifests, covering data wrangling, applied analysis, psychometrics, simulation, meta-analysis and research outputs. Install a local plugin directory extracted from its release tag with `agy plugin install <directory>`; see the [agent setup guide](docs/agent-setup.md#antigravity-cli). Shared skill instructions are not duplicated per host.

### Gemini CLI

The plugin is **not** yet packaged as a native Gemini extension. Gemini CLI can use individual skills through its skill installation or linking workflow; see the [agent setup guide](docs/agent-setup.md) for the distinction and example commands.

## Repository Layout

- `plugins/<plugin-name>/`: self-contained, independently versioned plugins.
- `plugins/<plugin-name>/skills/<skill-name>/SKILL.md`: focused agent instructions, with optional `references/`, `scripts/`, `assets/`, and agent metadata.
- `.agents/plugins/marketplace.json`: Codex public catalog.
- `.claude-plugin/marketplace.json`: Claude Code public catalog.
- `docs/`: repository-wide [architecture](docs/architecture.md), [roadmap](docs/roadmap.md), [naming conventions](docs/naming-conventions.md), [release policy](docs/release-process.md), and [agent setup](docs/agent-setup.md).
- `AGENTS.md`: instructions for agents contributing to this repository.

The published marketplace entries point to **plugin-specific Git release tags**, not to in-progress changes on `main`. Work-in-progress changes belong in the relevant plugin's `CHANGELOG.md` under `Unreleased` until a new release is ready. See [release process](docs/release-process.md).

For `quarto-publishing` specifically, its own [architecture](plugins/quarto-publishing/docs/architecture.md) describes the mature target and its [roadmap](plugins/quarto-publishing/docs/roadmap.md) describes incremental delivery. The global roadmap is not a substitute for either.
