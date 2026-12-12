# Ordered-Item CFA

Use for conventional single-group CFA in which the endogenous indicators are ordered categories. Preserve category meaning, thresholds, factor scaling, parameterization and the analysis sample.

## Decisions before fitting

WLSMV estimates using DWLS, with robust SEs and a mean/variance-adjusted test. It is not ordinary ML on integer codes. Check each category, sparse bivariate tables and the stability of the polychoric information. Declaring `ordered` does not fix an inappropriate latent-response assumption.

A single-group ordinal model fixes latent-response origins and scales for identification. The ordinary categorical fit uses delta, where residual variances are derived. Theta uses another scale convention; set `parameterization` when the analysis requires a particular choice, such as a workflow specifying theta for residual constraints. The examples set `std.lv = TRUE` to identify the factors by fixing their variances to one. Equality constraints across groups require a distinct invariance procedure.

When every observed endogenous variable is binary or ordinal and should be modeled as ordered, prefer `ordered = TRUE`. This includes an all-ordinal CFA even when the data frame also holds unused columns or the model has a continuous exogenous covariate. Code exogenous predictors separately according to their role and scale. For a model mixing continuous and ordinal endogenous variables, name the ordered subset or declare only those columns as ordered factors. If the intended columns are already correctly declared as ordered factors, use those classes directly. The standard ordinal call selects WLSMV automatically. State WLSMV in a comment or methods text when the default supplies the required estimator. Verify the effective options with `lavInspect(fit, "options")` in the inspection session when adapting the example to a different design.

Ordinal FIML is unavailable for this WLSMV route. The complete-data example relies on default listwise handling. With incomplete data, justify the strategy and report affected cases. Pairwise handling requires an explicit `missing = "pairwise"` and does not establish MAR inference. Do not silently impute, collapse categories or switch estimators to make the fit succeed.

## Resolve incomplete ordinal data explicitly

A request for ordinal FIML does not determine a substitute. First inspect item/category missingness, complete-case loss, univariate and pairwise coverage, and any missing exogenous covariates. Relate those patterns to the sampling process and intended population.

| Candidate strategy | Required decision and support boundary |
| --- | --- |
| `missing = "listwise"` | Establish why a complete-case subset supports the target inference; MCAR is a sufficient missingness condition for the usual justification, not a condition established by a small missing percentage. Report retained/excluded N. The executed ordinal examples are complete data. |
| `missing = "pairwise"` | lavaan's ordinal WLS route uses available univariate information for thresholds and available pairs for correlations. Inspect unequal coverage and correlation-matrix stability. This is not FIML or a generic MAR solution. Its incomplete-data estimation/comparison behavior is not validated by this slice. |
| Ordinal imputation or another estimation framework | Specify assumptions, imputation/analysis compatibility and appropriate pooling or inference as a separate workflow. This slice provides no validated MI/latent combination or replacement estimator recipe. |

Keep any proposed incomplete-data fit conditional until that choice is justified; do not present a convenient fallback as resolved. For comparison, verify compatible analysis rows, categories and estimation inputs; separately assess identification and information adequacy within each model. Equal nominal sample sizes alone are insufficient. Missing exogenous covariates can introduce additional deletion depending on the model options. A sensitivity analysis may be needed when reasonable missingness assumptions differ.

## Inspect and compare two ordered-item models

Use a data frame named `ordinal_cfa_items` with one row per respondent and only the eight indicators `a1` through `a4` and `b1` through `b4`. Their codes or factor levels must follow the intended category order. The [ordered CFA indicators](example-data.md#ordered-cfa-indicators) supply complete responses in four categories. The models differ by one prespecified residual covariance.

Before fitting, compare observed frequencies to the intended categories. For a quick inspection use `lapply(ordinal_cfa_items, table, useNA = "ifany")`. A category absent from a numeric column can be absent from the table too. For a frequency audit, show all intended levels and keep the affected counts. Use the [diagnostic guide](reporting-and-comparisons.md#choose-a-diagnostic-for-the-decision) for sparse pairs or unexpected thresholds.

```r
library(lavaan)

# Model 1: threshold model with two correlated domains ----
model_ordinal <- '
  domain_a =~ a1 + a2 + a3 + a4
  domain_b =~ b1 + b2 + b3 + b4
'
fit_ordinal <- cfa(
  model_ordinal,
  data = ordinal_cfa_items,
  ordered = TRUE,
  std.lv = TRUE
)
summary(fit_ordinal, standardized = TRUE, fit.measures = TRUE)

# Model 2: the declared residual association ----
model_ordinal_residual <- '
  domain_a =~ a1 + a2 + a3 + a4
  domain_b =~ b1 + b2 + b3 + b4
  a2 ~~ a4
'
fit_ordinal_residual <- cfa(
  model_ordinal_residual,
  data = ordinal_cfa_items,
  ordered = TRUE,
  std.lv = TRUE
)
summary(fit_ordinal_residual, standardized = TRUE, fit.measures = TRUE)

# Descriptive comparisons, with the same scaled family ----
psymetrics::compare_model_fit(
  independent = fit_ordinal,
  residual = fit_ordinal_residual
)
```

Only when comparing standardized parameters and their intervals, add this view.

```r
psymetrics::compare_model_estimates(
  independent = fit_ordinal,
  residual = fit_ordinal_residual,
  standardized = "std.all"
)
```

The prespecified nested restriction here also permits a separate difference test.

```r
# Inferential comparison uses the adjusted native procedure ----
lavTestLRT(fit_ordinal_residual, fit_ordinal)
```

Before interpretation, verify both solutions and inspect warnings. When assessing the declared pair, compare the same correlation residual on the underlying response scale.

```r
lavResiduals(fit_ordinal)$cov["a2", "a4"]
lavResiduals(fit_ordinal_residual)$cov["a2", "a4"]
```

In lavaan 0.7.3 the compact residual table omits this pair in the second example fit. Check the named matrix entry even when a row disappears from that display. A smaller residual for this pair cannot establish the substantive explanation. Inspect the remaining pairs for local misfit. Include the relevant evidence when it informs the comparison.

Here the variables, categories, sample, identification, estimator and parameterization coincide, and one residual covariance is restricted to zero. This example does not validate multigroup invariance or arbitrary comparisons of ordinal models. A difference-test table can display unscaled constituent chi-square values while calculating an adjusted difference.

## Scaled versus separately named robust indices

The side-by-side fit comparison uses `cfi.scaled`, `tli.scaled`, `rmsea.scaled` and corresponding scaled RMSEA interval endpoints. SRMR is reported on its native definition. These choices coexist with WLSMV's robust SEs and adjusted test.

The parameter comparison uses standardized coefficients and their intervals. For a question about thresholds, original-metric coefficients or indicator R², extract those quantities from the fitted model as needed.

The optional `cfi.robust`, `tli.robust` and `rmsea.robust` use separate corrections and may differ from the scaled indices or be unavailable. Report the family used and explain any substitution. The example uses 90% RMSEA intervals and 95% parameter intervals.

Neither family supplies a universal model-acceptance threshold. Evaluate category behavior, residual dependence, factor definition, sample information and plausible alternative explanations. WLSMV does not produce ordinary likelihood AIC/BIC for ranking these models.

To locate free parameters with missing SEs during diagnosis, use the `free` and `se` fields of `parTable()`. The `free` field is absent from `parameterEstimates()`.

Fewer observed categories do not automatically change model degrees of freedom: with freely estimated thresholds, observed statistics and free parameters can decrease together. Inspect native df and the model constraints rather than deriving df or a model comparison from category counts alone.

## Sources and checked API

- [lavaan categorical variables](https://lavaan.ugent.be/tutorial/cat.html) and [options](https://search.r-project.org/CRAN/refmans/lavaan/html/lavOptions.html): ordered estimation, parameterization and missing-data support.
- [Flora and Curran (2004)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3153362/): latent-response assumptions and robust WLS evidence.
- [lavaan fitMeasures](https://search.r-project.org/CRAN/refmans/lavaan/html/fitMeasures.html) and [lavTestLRT](https://search.r-project.org/CRAN/refmans/lavaan/html/lavTestLRT.html): index families and valid difference tests.
- [psymetrics model_fit source](https://github.com/brianmsm/psymetrics/blob/v0.5.0/R/model_fit-lavaan.R): default scaled selection.

Executed with lavaan 0.7.3 and psymetrics 0.5.0. Default, explicit standard/scaled/robust extraction and native uncertainty are checked in the [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md).
