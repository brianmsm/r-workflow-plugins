# R Psychometrics

Edit and verify R workflows for item diagnostics, reliability, factor analysis, SEM, measurement invariance, unidimensional IRT and linking across forms.

**Release: 0.4.0.** Independently versioned as `r-psychometrics-v0.4.0`, with Codex, Claude Code and Antigravity CLI adapters. Native discovery and sampled behavior are documented in the [release evidence](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/docs/research-methods-release-evidence.md); this is not a guarantee that arbitrary generated code is correct.

## Implemented skills

| Skill | Use it for | Detailed support |
| --- | --- | --- |
| [r-item-and-reliability-analysis](skills/r-item-and-reliability-analysis/SKILL.md) | Declared item keys/scores, distributions and reliability evidence | Raw/standardized alpha, item-rest diagnostics, anchored 2PL DIF and conventional CFA-based reliability on continuous and ordinal score metrics |
| [r-exploratory-factor-analysis](skills/r-exploratory-factor-analysis/SKILL.md) | Dimensional exploration, retention and rotation | `psych::fa()`/`fa.parallel()`; ordinal `lavaan::efa(ordered = TRUE, estimator = "WLSMV")` |
| [r-cfa-sem](skills/r-cfa-sem/SKILL.md) | Confirmatory measurement and basic structural/path models, including path diagrams and mediation | General factors, structural ESEM, continuous ML/MLR, ordinal WLSMV, native diagnostics, supported psymetrics extraction, nested tests and defined-parameter inference |
| [r-measurement-invariance](skills/r-measurement-invariance/SKILL.md) | Compare measurement across independent groups | Continuous MLR and ordered WLSMV examples with partial constraints |
| [r-irt](skills/r-irt/SKILL.md) | Calibrate and score a single trait | Rasch, 2PL, graded and partial-credit models |
| [r-irt-linking-equating](skills/r-irt-linking-equating/SKILL.md) | Assess comparability, place forms on a common metric or convert totals | Anchor evidence, separate, concurrent and fixed 2PL calibrations, true and observed scores, classical NEAT |

In Codex, invoke `$r-psychometrics:r-cfa-sem` with the plugin or `$r-cfa-sem` with a standalone skill. You can also request the task in ordinary language. Host-specific namespacing and discovery depend on the agent. These instructions can operate independently; `r-analytic-coding-principles` is an optional companion, not an installation dependency.

## Working principles

Keep each model's syntax, native fitting call and `summary(..., fit.measures = TRUE, standardized = TRUE)` together. Preserve item/score definitions, identification, estimators, missing-data handling and uncertainty. The method references describe the expected inputs so the analysis can start with an existing data frame. Follow the linked example data sections to reproduce a synthetic case.

Native model objects and diagnostics are primary. The verified psymetrics layer uses `model_fit()`, `compare_model_fit()`, `model_estimates()` and `compare_model_estimates()` for supported lavaan classes. Comparison tables are descriptive; inferential model comparisons use explicit valid native procedures.

**WLSMV reports scaled indices by default.** Adjusted tests/SEs and the separately named `.robust` fit-index variants are distinct. The known [psymetrics covariance-label issue #55](https://github.com/brianmsm/psymetrics/issues/55) is documented; this plugin does not modify that package.

[Inference for derived effects](skills/r-cfa-sem/references/indirect-effects-inference.md) covers single-level contrasts and conditional indirect effects. Ordinary regression moderation is handled by the applied regression workflow. The published tag above identifies the currently distributed version.

## Packages and evidence

Examples were executed with R 4.6.1, psych 2.6.9, lavaan 0.7.3, semTools 0.5.10 and psymetrics 0.5.0. dplyr and tidyr support data preparation and item summaries. The source examples for IRT and anchored DIF require `mirt`. See the dedicated tests for additional dependencies.

See [validation](docs/validation.md) for numerical comparisons, negative cases, actual behavioral evidence and remaining limitations. The synthetic checks run the linked data preparation and the documented analysis blocks, then compare the results with native output or formulas.

The [linking checks](tests/irt-linking-equating.R) fit simulated `equateIRT` forms using `mirt` and combine responses by item ID with `dplyr`. The position-based and classical alternatives use `plink` and `equate` respectively. The independent observed-score calculation uses `statmod` quadrature. From the repository root run `Rscript --vanilla plugins/r-psychometrics/tests/irt-linking-equating.R`.

```sh
Rscript --vanilla plugins/r-psychometrics/tests/synthetic-validation.R plugins/r-psychometrics
Rscript --vanilla plugins/r-psychometrics/tests/independent-ordinal-validation.R
Rscript --vanilla plugins/r-psychometrics/tests/indirect-effects-inference.R
Rscript --vanilla plugins/r-psychometrics/tests/reporting-metric-validation.R
```

The second script uses a separately designed ordinal fixture to check fit families, standardized uncertainty and corrected nesting. The other focused scripts check derived-effect inference and reporting on raw and standardized metrics. Run these commands from the monorepo root with the listed packages installed. For a standalone copy, invoke the scripts from that copy and pass the plugin directory as an argument to the synthetic and indirect-effects scripts.

## Boundaries

[Architecture](docs/architecture.md) defines ownership and [roadmap](docs/roadmap.md) separates worked cases from deferred extensions.

Private source collections informed reusable workflow requirements. The examples ship with synthetic data preparation and use public R packages. Host manifests preserve this monorepo's Codex/Claude layout and add the minimal Antigravity adapter. See release evidence for actual native-host coverage.

## Installation

From the registered `r-workflow-plugins` marketplace:

```sh
codex plugin add r-psychometrics@r-workflow-plugins
claude plugin install --scope user r-psychometrics@r-workflow-plugins
```

Install with Antigravity CLI from the tagged directory. See [agent setup](https://github.com/brianmsm/r-workflow-plugins/blob/main/docs/agent-setup.md#antigravity-cli) for updates and verification.

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-psychometrics-v0.4.0/plugins/r-psychometrics
```
