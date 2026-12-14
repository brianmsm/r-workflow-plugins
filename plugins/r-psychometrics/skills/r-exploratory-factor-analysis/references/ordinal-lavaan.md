# Ordinal EFA with lavaan WLSMV

Use for a measurement-only exploratory factor model of ordered responses. This is supported EFA, not a claim of support for ESEM with structural regressions.

## Measurement and estimator choices

An ordinal model treats categories as thresholds on underlying responses. Polychoric correlations rely on a latent response distribution; check category frequencies, empty bivariate cells and sample coverage. Avoid choosing Pearson versus ordinal treatment solely from the number of categories.

With `ordered = TRUE`, the default WLSMV route estimates parameters by DWLS and uses adjusted SEs and a mean/variance-adjusted test. This is more than fitting a polychoric matrix with ordinary ML or MINRES. The input below contains only the intended item columns. An ID or continuous covariate must not be included in that shortcut.

Oblimin is justified here because the domains may correlate. The version-tested rotation-list syntax exposes the oblique assumption and starts. A fixed seed supports replay of stochastic starts; plausible alternative solutions still require inspection. The default nonnegative-variance bounds can hold an estimate at the boundary, so convergence with a zero uniqueness is not automatically reassuring.

## Category counts, retention and extraction

Use `ordinal_items`, one row per independent respondent and one column per ordered item, with categories in instrument order. For a standalone run, prepare the [ordinal indicator data](example-data.md#ordinal-indicators). The example is complete and uses scores 1–4. Parallel analysis uses the psych defaults for MINRES and the 95th percentile. Retain the polychoric and resampling options for the ordinal reference distribution.

```r
library(lavaan)
library(dplyr)
library(tidyr)

ordinal_items |>
  pivot_longer(everything(), names_to = "item", values_to = "category") |>
  count(item, category)

# Ordinal retention evidence; resampling preserves marginal categories ----
set.seed(20322)
parallel_ordinal <- psych::fa.parallel(
  ordinal_items,
  cor = "poly",
  fa = "fa",
  n.iter = 50,
  sim = FALSE,
  plot = FALSE
)
parallel_ordinal$nfact

# Compare plausible counts on the scaled fit family ----
set.seed(20323)
efa_one <- efa(
  data = ordinal_items,
  nfactors = 1,
  ordered = TRUE,
  output = "lavaan"
)
efa_ordinal <- efa(
  data = ordinal_items,
  nfactors = 2,
  ordered = TRUE,
  rotation = list("oblimin", rstarts = 30),
  output = "lavaan"
)
fit_fields <- c("cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr")
rbind(
  one_factor = fitMeasures(efa_one, fit_fields),
  two_factors = fitMeasures(efa_ordinal, fit_fields)
)

# Inspect the selected fitted solution ----
standardizedSolution(efa_ordinal)
```

The example uses complete data and relies on default listwise handling. With missing data, inspect the pattern and used N and choose a supported strategy. Ordinal FIML is unavailable for this route. Pairwise handling requires an explicit choice and does not establish MAR inference. Incomplete-data EFA estimation and comparison are outside this recipe's executed validation.

The example compares **scaled** fit across factor counts and reports standardized parameters for the selected solution. WLSMV's adjusted inference is distinct from selecting `cfi.robust`, `tli.robust` or `rmsea.robust`; those are separate optional alternatives. SRMR has no parallel `.scaled` variant in this recipe. Do not calculate ordinary likelihood AIC/BIC or subtract adjusted chi-square values for factor-count tests.

For a full fit comparison, extend the same `fitMeasures()` request with `"chisq.scaled"`, `"df.scaled"`, `"pvalue.scaled"`, `"rmsea.ci.lower.scaled"` and `"rmsea.ci.upper.scaled"`. Label the RMSEA confidence level. For local fit, inspect `head(lavResiduals(efa_ordinal, output = "table"))` on the selected solution and verify the residual ordering. For a complete check, inspect `lavResiduals(efa_ordinal)$cov` because a compact table can omit pairs.

## Interpretation and support

Inspect native warnings, admissibility and residual structure in your R session. Report local residuals when they inform factor retention or interpretation. Compare rotated solutions after acknowledging factor permutations and sign changes; compare implied correlations when testing equivalent representations. Report pattern coefficients, factor correlations and threshold/uniqueness behavior. Investigate substantive reasons for weak factors or cross-loadings before deleting items. Combine category-appropriate parallel analysis, residuals, factor definition and replication; do not import a delta-CFI threshold from invariance testing as a factor-count acceptance rule.

For a multi-count overview alone, use the default `efaList` with its native `summary()` or `fitMeasures()` method. Request `output = "lavaan"` for a single count when you need fitted-model accessors such as `standardizedSolution()` or `lavResiduals()`. Support in psymetrics still needs to be established for the specific model.

## Sources and checked API

- [lavaan EFA tutorial](https://lavaan.ugent.be/tutorial/efa.html) and [efa manual](https://search.r-project.org/CRAN/refmans/lavaan/html/efa.html): measurement-only EFA, return classes and rotations.
- [lavaan categorical tutorial](https://lavaan.ugent.be/tutorial/cat.html): ordered outcomes, DWLS/adjusted inference and FIML boundary.
- [Flora and Curran (2004)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3153362/): ordinal factor-estimation assumptions and finite-sample behavior.
- [psych parallel analysis](https://personality-project.org/r/psych/help/fa.parallel.html): category-aware retention evidence.

Executed with lavaan 0.7.3 and psych 2.6.9. In lavaan 0.7.3, rotation options in `rotation = list(...)` replace the deprecated `rotation_args` interface; inspect help for the actual installed version instead of changing an established environment. Validation is recorded [here](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md).
