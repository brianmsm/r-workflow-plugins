---
name: r-cfa-sem
description: "Use when diagramming, specifying, fitting, diagnosing or comparing continuous or ordinal CFA and basic single-level SEM/path models in R with lavaan, including mediation, conditional effects, derived-parameter uncertainty and supported psymetrics reporting. Includes continuous and ordinal bifactor models, continuous S-1, second-order factors and structural ESEM."
---

# CFA and Basic SEM

For a research script, use `r-analytic-coding-principles` when available to decide which checks belong in the delivered code.

For single-group CFA and single-level path or latent models, start from the supplied hypotheses, syntax, data or fit. The study design determines covariate choice and whether paths support causal claims. Even perfect fit in a saturated path model provides no test of those assumptions.

- **Drawing, reading or auditing a model?** Use the [path diagram guide](references/path-diagrams.md). Hypotheses or syntax suffice for a conceptual or specification diagram. Reserve numerical labels for fitted results.
- **Testing equality across independent groups or comparing latent means?** Use `r-measurement-invariance`. For basic IRT use `r-irt`. Multilevel and longitudinal SEM, latent interactions, mixtures and survey/MI combinations require separate validation.

## Specify the model and target

Identify the sampling unit, observed and latent variables, indicator and outcome scales, covariate coding, prespecified paths and target parameters. Set each latent scale with a marker loading or `std.lv = TRUE`, for example. One or two indicators require defensible additional information or constraints. Check degrees of freedom, information and parameter plausibility before claiming identification even with positive df.

- **General score.** Decide whether the general factor acts [directly on items alongside specifics](references/general-factors.md#direct-general-and-specific-effects) or [through first-order domains](references/general-factors.md#indirect-general-effects). For ordered items see [ordered bifactor scoring](references/general-factors.md#ordered-bifactor). Use [continuous S-1](references/general-factors.md#reference-domain-s-1) when a domain defines the construct by design.
- **Structural paths.** Specify the regressions for [observed variables](references/basic-sem.md#observed-path-example) or [confirmatory latent SEM](references/basic-sem.md#confirmatory-latent-sem-example). For continuous rotated predictors, check how the orientation affects paths with [structural ESEM](references/structural-esem.md).
- **Derived effects.** Label coefficients and define the function and metric with `:=`. Compare indirect routes with [one contrast in the joint fit](references/basic-sem.md#several-routes-from-the-same-exposure-to-the-same-outcome) to retain their covariance. For moderation in SEM, specify [conditional effects and contrasts](references/indirect-effects-inference.md#conditional-indirect-effects-and-contrasts) at supported moderator values. Use the regression workflow for standalone observed regression.

## Choose estimation and uncertainty

- **Continuous indicators.** Choose ML or MLR according to assumptions and inference needs. Justify FIML from the model and missingness assumptions. Check actual exclusions when exogenous covariates are incomplete. See [continuous CFA](references/continuous-cfa.md) for likelihood conventions, missing covariates and a nested example.
- **Ordered outcomes or indicators.** Check category order and support. Use existing ordered factors or, when all observed endogenous variables are ordered, prefer `ordered = TRUE` even with continuous exogenous predictors. For mixed outcomes declare only the ordered subset. Verify the effective estimator, identification and missing-data policy. Ordinal WLSMV cannot use FIML. Inspect missingness and coverage before choosing a supported alternative. See [ordinal CFA](references/ordinal-cfa.md) for incomplete data, parameterization and worked fits.
- **Intervals for defined effects.** Choose [delta or joint Monte Carlo inference](references/indirect-effects-inference.md#delta-and-monte-carlo-intervals) or a [bootstrap interval](references/indirect-effects-inference.md#choose-and-audit-the-interval). Check compatibility with the estimator and global test. [Audit resamples](references/indirect-effects-inference.md#audit-the-bootstrap-in-the-inspection-session) even when only one interval is requested. Disclose consequential failures.

Keep each syntax string beside its native `cfa()` or `sem()` call and any standalone overview. In interactive CFA, attach lavaan and show `summary(fit, standardized = TRUE, fit.measures = TRUE)` there for each model's loadings, correlations and fit. Place comparisons after both fits.

## Diagnose the solution

Inspect native warnings, convergence and post-checks in the R session. Successful extraction cannot establish admissibility. Investigate improper variances or covariances, extreme correlations and missing SEs. For free parameters use `parTable(fit)` fields `free` and `se`. An empty filter on `parameterEstimates()` can hide problems because it lacks `free`.

For a diagnostic request, show [evidence relevant to the decision](references/reporting-and-comparisons.md#choose-a-diagnostic-for-the-decision), such as coverage, sparse categories or the largest local discrepancies via `head(lavResiduals(fit, output = "table"))` where supported. Include targeted checks when requested or consequential. Keep routine status flags in the inspection session.

Interpret fit with model size, df, actual sample, estimator, uncertainty and relevant local findings. Avoid universal CFI/RMSEA/SRMR cutoffs. Treat modification indices and expected parameter changes as exploratory. Respecification needs substantive justification and later validation.

## Report and compare

Retain editable code and native fits. Report estimation choices, estimates, uncertainty, diagnostic limitations and supported conclusions. Extract additional quantities only for a distinct question or downstream use and reuse them. Check [psymetrics support](references/reporting-and-comparisons.md#supported-surface) before using its tables.

- **Fit.** Label the [index family](references/reporting-and-comparisons.md#preserve-the-intended-fit-family). Default to scaled indices for WLSMV. Robust SEs and an adjusted test do not imply `cfi.robust` or `rmsea.robust`. Choose those alternatives explicitly.
- **Coefficients.** Match [SEs and intervals](references/reporting-and-comparisons.md#match-parameter-metric-and-uncertainty) to raw, `std.lv`, `std.all` or `std.nox` estimates. The overview's SEs ordinarily apply to raw estimates. For standardized uncertainty use `standardizedSolution(fit, output = "text")` where supported. For focused tables try `psymetrics::model_estimates()` or `psymetrics::compare_model_estimates()`. Check off-diagonal `~~` rows against the native metric. Correct raw covariances labeled “Correlation” in the presentation without modifying psymetrics 0.5.0 ([issue #55](https://github.com/brianmsm/psymetrics/issues/55)).
- **Comparisons.** Show `psymetrics::compare_model_fit()` directly for descriptive fit. It establishes neither equality nor invariance. Before a [native difference test](references/reporting-and-comparisons.md#separate-descriptive-and-inferential-comparison), identify the nesting constraints and verify admissibility, identical cases, variables and categories, compatible estimation, identification and correction. Use the adjusted result from `lavTestLRT()` when required. Never subtract scaled chi-squares. WLSMV lacks ordinary likelihood AIC/BIC.

Use a path diagram for structure. To compare loadings or paths, plot estimates with matching intervals on a common metric and distinguish fixed markers from estimated terms. For an indirect effect, pass the product and its own limits to `r-research-visualization`. For exact parameters and fit, give `r-statistical-tables` the estimator, fit family and interval method. Publishing handles layout.
