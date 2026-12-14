# R Applied Analysis

Portable, research-editable R instructions for descriptive/comparative analysis, ordinary and mixed regression, missing data and complex-survey inference.

**Release: 0.2.0.** Independently versioned as `r-applied-analysis-v0.2.0`, with Codex, Claude Code and Antigravity CLI adapters. Native discovery and sampled behavior are documented in the [release evidence](https://github.com/brianmsm/r-workflow-plugins/blob/r-applied-analysis-v0.1.0/docs/research-methods-release-evidence.md); this is not a guarantee that arbitrary generated code is correct.

## Implemented skills

| Skill | Main task | Bounded initial support |
| --- | --- | --- |
| [r-descriptive-and-comparative-analysis](skills/r-descriptive-and-comparative-analysis/SKILL.md) | Describe distributions, compare groups and estimate simple associations | Explicit denominators; independent/paired means; independent categorical comparisons; Pearson/Spearman and rank methods |
| [r-regression-analysis](skills/r-regression-analysis/SKILL.md) | Specify, diagnose and interpret ordinary models | Linear models, HC3 covariance, interactions, binary, ordinal and multinomial logit, Poisson and quasi-Poisson, named contrasts/predictions |
| [r-survey-analysis](skills/r-survey-analysis/SKILL.md) | Preserve sampling-design inference | Taylor designs, domains, means/proportions/totals, Gaussian/quasibinomial survey regression and a stratified jackknife example |
| [r-missing-data](skills/r-missing-data/SKILL.md) | Investigate incomplete data | Single-level mice, scalar pooling and sensitivity |
| [r-mixed-models](skills/r-mixed-models/SKILL.md) | Model repeated or clustered records | Gaussian and binary mixed effects, dependence and prediction targets |

Use a skill explicitly by name or provide a matching research task. Natural-language selection is host-dependent; the validation record distinguishes bounded agent task selection from actual host discovery. Each skill links its conditional references; there is no mandatory router or installation dependency on another plugin.

## Working style and package roles

Keep each model's formula, consequential arguments, estimation, inspection and results together. Use tidyverse for visible preparation and ggplot2 for researcher-authored displays. Native `stats` and `survey` functions own estimation; `parameters` and `performance` provide class-appropriate extraction/diagnostics. The optional `r-analytic-coding-principles` capability complements this workflow.

Use `emmeans`, `effectsize` or `marginaleffects` when their estimands answer the question. For publication deliverables, pass the verified results to optional `r-research-visualization` or `r-statistical-tables`. Preserve the sample, scale, variance and interval method in the handoff.

No automatic package installation, model factories or environment bootstrap is included. Examples use synthetic or public package data. Short inputs that illustrate denominators, missingness or ties appear alongside the analysis. Regression and survey references link to the data setup for readers who want to reproduce the examples. The numerical tests require the packages they exercise to be present. See the tested versions in [validation](docs/validation.md).

## Verification

From the repository root:

```bash
Rscript --vanilla plugins/r-applied-analysis/tests/numerical-validation.R plugins/r-applied-analysis
Rscript --vanilla plugins/r-applied-analysis/tests/missing.R plugins/r-applied-analysis
Rscript --vanilla plugins/r-applied-analysis/tests/mixed.R
```

The developer tests execute the documented setup and analysis fences in dependency order with synthetic or public package data. They compare results with independent formulas and native outputs.

See [validation](docs/validation.md) for the actual execution, methodological review, behavioral cases and remaining evidence limits. Manifests follow this repository's Codex/Claude compatibility convention; schema checks alone do not establish host installation.

## Boundaries and next stage

[Architecture](docs/architecture.md) defines task handoffs. [Roadmap](docs/roadmap.md) tracks validation requirements and extensions.

Measurement/SEM, Monte Carlo execution, document publishing and data-import semantics have separate homes. Advanced causal methods, survival, spatial/small-area analysis and survey-plus-imputation/multilevel/latent combinations are outside the initial support claim. These boundaries describe tested plugin capabilities, not a reason to refuse an otherwise valid user request.

## Installation

From the registered `r-workflow-plugins` marketplace:

```sh
codex plugin add r-applied-analysis@r-workflow-plugins
claude plugin install --scope user r-applied-analysis@r-workflow-plugins
```

Install with Antigravity CLI from the tagged directory. See [agent setup](https://github.com/brianmsm/r-workflow-plugins/blob/main/docs/agent-setup.md#antigravity-cli) for updates and verification.

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-applied-analysis-v0.2.0/plugins/r-applied-analysis
```
