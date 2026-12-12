---
name: r-cfa-sem
description: "Use when diagramming, specifying, fitting, diagnosing or comparing continuous or ordinal CFA and basic single-level SEM/path models in R with lavaan, including mediation, conditional effects, derived-parameter uncertainty and supported psymetrics reporting. Multigroup invariance, ESEM and advanced latent models require separate workflows."
---

# CFA and Basic SEM

Keep the scientific specification and native estimation visible. This is the technical home for conventional single-group CFA and basic observed-path/latent SEM; the research design still determines what structural coefficients mean.

## Specify Before Interpreting

- Establish the sampling unit, indicator/outcome scales, latent versus observed variables, covariate coding, prespecified paths, missing-data handling and target parameters.
- Identify each latent scale (e.g. a marker loading or `std.lv = TRUE`) and inspect model degrees of freedom, information and parameter plausibility. Positive df alone does not prove identification. A one-indicator or two-indicator factor needs defensible additional information/constraints; do not add arbitrary restrictions to make it run.
- Keep each model's syntax string and native fit adjacent. If a standalone overview is the output, put it next to the fit. Place comparisons after the models they use.

For creating, interpreting or auditing a path diagram, read [path-diagrams.md](references/path-diagrams.md). A conceptual or diagram-only request can start from the supplied hypotheses or specification without fitting a model.

## Select the Estimation Path

- For continuous CFA, read [continuous-cfa.md](references/continuous-cfa.md). Choose ML/MLR from the analysis assumptions and inference needs; make any likelihood-based missing-data strategy explicit. FIML relies on a defensible missingness/model argument, and missing exogenous covariates require special attention.
- For ordered endogenous indicators, read [ordinal-cfa.md](references/ordinal-cfa.md). When lavaan needs an ordinal declaration and every observed endogenous variable is ordered, prefer `ordered = TRUE` over passing an item-name vector or converting columns solely for the fit. Use the ordered subset in a mixed model. Existing ordered-factor classes can carry the declaration. Document the effective estimator, identification and missing-data policy. Inspect unresolved missingness before choosing a supported strategy; ordinal WLSMV does not support FIML.
- For basic structural equations or indirect effects, read [basic-sem.md](references/basic-sem.md). Specify structural coefficients and derived parameters explicitly. An observed-path model may be saturated; its perfect global fit cannot validate causal assumptions.

For uncertainty in a product, sum, difference or conditional effect defined in a SEM, read [indirect-effects-inference.md](references/indirect-effects-inference.md). Identify the target function and metric before choosing delta, Monte Carlo or bootstrap inference. For moderation in a standalone observed regression, use the ordinary regression workflow.

## Diagnose Before Reporting

Use the [diagnostic guide](references/reporting-and-comparisons.md#choose-a-diagnostic-for-the-decision) to investigate sample coverage, category support, identification or local misfit. Preserve the evidence that supports or limits the interpretation.

- **Verify admissibility:** start with native warnings and the fitted solution in your R session. Use targeted checks for convergence, inadmissible variances or covariances, extreme correlations, missing SEs, sparse categories or residual dependence when fit status or interpretation requires them.
- **Check parameter extraction correctly:** `parTable(fit)` has `free` and `se` fields; `parameterEstimates()` does not expose `free`. An empty selection or a working extractor is not evidence of an acceptable solution.
- **Separate verification from reporting.** Inspect convergence, post-checks and estimation warnings in your R session. For an ordinary request for diagnostics, show evidence about the model, such as `head(lavResiduals(fit, output = "table"))` for the largest local discrepancies when supported. Leave routine status flags and pass/fail tables in the inspection session. Show a targeted check when a finding affects interpretation or the user requests it.

Report fit with model size, df, sample, estimator and uncertainty. Include local results when they address the research question or explain a consequential finding. Do not accept/reject a model using universal CFI/RMSEA/SRMR cutoffs. Modification indices and expected parameter changes are exploratory diagnostic information. Changes require substantive justification and later validation.

## Report and Compare on the Correct Metric

Before writing fit or parameter output, read [reporting-and-comparisons.md](references/reporting-and-comparisons.md) for psymetrics calls, fit-index families and standardized uncertainty.

- **Inspect each CFA where it is fitted.** In an interactive analysis keep the specification, `cfa()` and `summary(fit, standardized = TRUE, fit.measures = TRUE)` together for each model. Read the loadings, correlations and fit there. Inspect warnings and admissibility separately.
- **Add a view for a distinct question.** Show `psymetrics::compare_model_fit()` directly for side-by-side fit. For standardized uncertainty use `standardizedSolution(fit, output = "text")` when supported. For focused tables try `psymetrics::model_estimates()` or `psymetrics::compare_model_estimates()` on the fits.
- **Avoid redundant extraction.** Skip subsets of the parameter table that merely repeat the overview. Keep an extraction for a downstream use or a requested quantity missing from the display, such as a particular local residual. Reuse it across outputs.
- **Keep scaled fit indices as the WLSMV default.** WLSMV's robust SEs and adjusted test statistic do not mean that `cfi.robust`/`rmsea.robust` were reported. Label the chosen family and use those distinct alternatives only deliberately.
- Distinguish raw estimates, `std.lv`, `std.all` and `std.nox`, including their SEs/intervals. In psymetrics 0.5.0, an unstandardized off-diagonal covariance may be labeled “Correlation” ([issue #55](https://github.com/brianmsm/psymetrics/issues/55)); verify the native metric and correct the presentation without modifying the package.
- A side-by-side table is not a test of equality or invariance. Establish nesting, identical observed variables/cases, compatible estimation, constraints and correction before an explicit native difference test. Never subtract scaled chi-square statistics manually. WLSMV does not supply ordinary likelihood AIC/BIC.

## Scope and Delivery

Deliver editable code, native fit objects, the actual sample/estimation choices, estimates and uncertainty, diagnostic findings and supported comparison conclusions. Use optional `r-analytic-coding-principles` for research organization; no sibling installation path is required. Applied expertise owns design/covariate/causal arguments; publishing owns document layout.

Standard continuous/ordinal multigroup invariance and basic unidimensional IRT are a second delivery with separate validation. ESEM, DIF, networks, bifactor/S-1, linking, multilevel/longitudinal SEM, latent interactions, mixtures and survey/MI/latent combinations are deferred. Do not manufacture support for these from a generic reporting API.
