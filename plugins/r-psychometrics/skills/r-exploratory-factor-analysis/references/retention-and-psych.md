# Retention and EFA with psych

Use for common-factor exploration with approximately continuous indicators, or adapt the correlation model deliberately for categorical items. The example uses independent respondents and complete synthetic data.

## Retention is a judgment supported by evidence

Define the item domain before using numerical screens. Inspect sparse categories, variance, pairwise coverage and positive definiteness. A significant Bartlett test only rejects an identity correlation matrix; KMO and sample-size rules do not certify a solution.

Use common-factor parallel analysis (`fa = "fa"`) and a defensible extraction method, not the PCA default from another function. Match the parallel-analysis correlation choice to the response model: `cor = "cor"` for Pearson or `cor = "poly"` for an ordinal latent-response argument. Report the null-generation/resampling method, number of replications and quantile. Sparse ordinal cells can destabilize polychorics; smoothing or continuity corrections are substantive decisions, not invisible repairs.

Consider adjacent plausible counts using scree, residual correlations, content coverage, sufficiently defined factors and replication. Do not turn `fa.parallel()`'s suggested number into a compulsory answer. A small Monte Carlo run tests the API, not retention uncertainty in a real application.

## Retention and extraction

Use `efa_items`, one row per independent respondent and only the continuous item columns. This example compares one and two common factors on complete records. For a standalone run, start with the [continuous indicator data](example-data.md#continuous-indicators). Its two generating domains provide a check on this illustration. Decide how many factors to retain from the evidence available in the actual study.

The example uses the psych defaults for Pearson correlations, MINRES and the 95th percentile of the parallel-analysis reference. The small iteration count is for illustration. Use enough draws to check stability. The explicit rotation labels distinguish the two candidates.

```r
library(psych)

# Retention evidence ----
set.seed(20312)
parallel_fit <- fa.parallel(efa_items, fa = "fa", n.iter = 50, plot = FALSE)
parallel_fit$nfact
parallel_fit$fa.values

# One factor ----
efa_one <- fa(efa_items, nfactors = 1, rotate = "none")
efa_one

# Two correlated factors ----
efa_two <- fa(efa_items, nfactors = 2, rotate = "oblimin")
efa_two
```

The native display includes the pattern, uniquenesses and, for correlated factors, their correlations. Inspect the structure separately for item–factor correlations. Examine residuals in the inspection session and show them when they inform retention or local fit.

```r
efa_two$Structure
residuals(efa_two, diag = FALSE)
```

Oblimin permits the theoretically plausible domain association. Use `loadings(efa_two)` for the pattern matrix and the fitted object's `Phi` for factor correlations. A display cutoff hides small coefficients; the full matrix is available for a table. The `Structure` matrix equals the pattern matrix times the factor-correlation matrix. With oblique factors, use the fitted object's `communality` for the diagonal of Lambda Phi Lambda-transpose. Factor signs and column order can change across equivalent solutions.

For a common-factor scree plot, use `fa.parallel(..., fa = "fa", plot = TRUE)`. In psych 2.6.9 this draws on the active graphics device and returns the `psych`/`parallel` result. Calling `plot(parallel_fit)` separately defaults to both PCA and factor series in that version. Check the observed and reference curves and label the extraction and correlation choices. A plot of the loading pattern is a different display, available with `plot(efa_two, labels = rownames(loadings(efa_two)))`. Interpret those axes as pattern coefficients and keep their ranges comparable across panels.

`psych::fa()` can use a matrix input with an appropriate `n.obs`, but a single sample size does not represent heterogeneous pairwise coverage. A polychoric matrix passed to minres is not the same estimator/inference as ordinal WLSMV; use the [lavaan ordinal reference](ordinal-lavaan.md) for that route. MINRES is not maximum likelihood, so its displayed approximations must not be promoted to a general likelihood comparison.

## Diagnostics and interpretation

Inspect negative or boundary uniquenesses, unstable/extreme factor correlations, residual patterns, weakly defined factors and convergence. If a matrix is not positive definite, investigate items, sparse cells and pairwise missingness before altering it. Data-driven deletion can sacrifice construct coverage and capitalize on sampling error.

Factor-score methods have different targets and determinacy. If scores will enter another model, state the scoring method and uncertainty limitations; an EFA score is not an error-free observed variable. Bootstrap/loading stability, rotation sensitivity or an independent confirmation sample may be justified, but are not replaced by one synthetic recovery result.

## Sources and checked API

- [psych fa manual](https://personality-project.org/r/psych/help/fa.html): extraction, rotations, pattern/structure and diagnostics.
- [psych fa.parallel manual](https://personality-project.org/r/psych/help/fa.parallel.html): common-factor/PCA distinction and correlation/null choices.
- [psych plot method](https://personality-project.org/r/html/plot.psych.html): native loading and residual plots for psych objects.
- [Fabrigar et al. (1999)](https://doi.org/10.1037/1082-989X.4.3.272): consequential EFA design and analysis decisions.
- [MacCallum et al. (1999)](https://doi.org/10.1037/1082-989X.4.1.84): sample adequacy depends on model conditions, not a universal ratio.

Checked with psych 2.6.9 and lavaan 0.7.3. Native loading/structure/residual relationships are tested in the [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md); this does not establish population recovery for arbitrary applications.
