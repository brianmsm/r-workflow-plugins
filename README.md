# R Workflow Plugins

Give your coding agent guidance for writing R scripts, analyzing data and publishing results. Explore the [plugin map](#plugin-map) or copy a request below.

## Installation

**Full installation (recommended)**

```text
Install all published plugins from brianmsm/r-workflow-plugins for this app.
Register the marketplace if needed or follow docs/agent-setup.md in the repo.
Skip existing installations, verify availability and report any gaps.
Then offer to configure R Analytic Core for this project.
```

<details>
<summary>Minimal installation · R coding and study planning</summary>

```text
Install only r-analytic-core and r-research-projects from
brianmsm/r-workflow-plugins for this app. Register the marketplace if needed
or follow docs/agent-setup.md in the repo. Verify both plugins.
```

</details>

<details>
<summary>Guided installation · choose plugins with a short interview</summary>

```text
Ask me up to three short questions about my research and deliverables.
Recommend the smallest useful set from brianmsm/r-workflow-plugins and
explain why. Once I agree, install and verify it for this app using
the repository's docs/agent-setup.md.
```

</details>

[Terminal instructions and supported apps](docs/agent-setup.md) · [How updates work](docs/agent-setup.md#updates)

<details>
<summary>Optional update request · if your app has not already updated the plugins</summary>

```text
Update outdated plugins I already use from brianmsm/r-workflow-plugins
to their latest published releases. Verify the versions and list any
new plugins separately.
```

</details>

## Starting a study or report

Open a fresh session and try one of these requests.

- [Start a study](plugins/r-research-projects/README.md#start-or-adjust-a-project) with “Help me set up an R study of workshop attendance and final grades.” The agent can save a brief, [configure Core](docs/agent-setup.md#choose-where-to-use-core) and check which skills and R packages the plan needs. It asks before installing anything missing.
- [Start a Quarto report](plugins/quarto-publishing/README.md#start-a-report) with “Help me choose the audience and format for my report on workshop results.” Choices apply to this report unless you ask to reuse them.

For an existing script, try “Use R Analytic Core to simplify this script and verify the results.”

## Plugin map

| I want to… | Plugin | Release |
| --- | --- | --- |
| Write or review analytical and teaching code | [`r-analytic-core`](plugins/r-analytic-core/) | v0.3.0 |
| Set up, plan or hand off a study | [`r-research-projects`](plugins/r-research-projects/) | v0.2.0 |
| Import, audit, transform or combine data | [`r-data-wrangling`](plugins/r-data-wrangling/) | v0.3.0 |
| Analyze surveys, missing data, regression or mixed models | [`r-applied-analysis`](plugins/r-applied-analysis/) | v0.2.1 |
| Assess reliability, factor models, invariance, IRT or score equating | [`r-psychometrics`](plugins/r-psychometrics/) | v0.4.0 |
| Simulate data, plan power or run Monte Carlo studies | [`r-simulation-methods`](plugins/r-simulation-methods/) | v0.3.0 |
| Synthesize independent or nested effects | [`r-meta-analysis`](plugins/r-meta-analysis/) | v0.1.1 |
| Create statistical figures and tables | [`r-research-outputs`](plugins/r-research-outputs/) | v0.1.1 |
| Set up reports and write documents and slides with Quarto | [`quarto-publishing`](plugins/quarto-publishing/) | v0.3.0 |
| Build a [Bento-Quarto presentation](https://github.com/brianmsm/quarto-bento) | [`quarto-bento`](plugins/quarto-bento/) | v0.2.3 |
| Maintain or render R Markdown documents | [`rmarkdown-workflows`](plugins/rmarkdown-workflows/) | v0.1.0 |
| Develop, check or release an R package | [`r-package-development`](plugins/r-package-development/) | v0.1.0 |

Each plugin has its own release tag. The [catalogs](docs/roadmap.md#source-map) publish 35 skills across 12 plugins.

[Architecture](docs/architecture.md) · [Contributing](AGENTS.md) · [Release process](docs/release-process.md) · [Integration tests](docs/research-methods-integration-evidence.md) · [Release evidence](docs/research-methods-release-evidence.md)
