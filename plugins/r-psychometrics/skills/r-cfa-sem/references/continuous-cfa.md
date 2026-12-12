# Continuous CFA

Use for conventional single-group CFA with continuous indicators. State the indicator metric, factor scale, residual assumptions and target sample before fitting.

## Identification, estimation and missingness

A factor's marker loading or variance sets its scale. The example uses default first-loading marker identification and estimates the factor variances. Do not also constrain extra loadings/variances without a substantive reason. Parameter counting is necessary but not sufficient for identification.

MLR retains ML point estimation with robust uncertainty and an adjusted test. It does not repair dependence, a wrong factor structure or missingness assumptions. For a defensible MCAR/MAR likelihood analysis, `missing = "fiml"` uses observed data under the specified model. Missingness tests cannot establish MAR. The worked example uses an independently imposed missingness pattern and omits observed exogenous covariates. In SEM with `fixed.x = TRUE`, missing covariates may still cause deletion; inspect the actual used cases and decide whether conditional, joint or supported `fiml.x` treatment is warranted. Changing `fixed.x` changes modeling assumptions.

For a reproduction, check whether the source uses normal or Wishart ML. With complete continuous data, lavaan’s default normal ML uses an N divisor for the sample covariance and N as the test multiplier. `likelihood = "wishart"` uses N − 1 for both. Keep the source convention explicit in the reproduction and justify the choice separately in follow-up models. [lavaan estimator documentation](https://lavaan.ugent.be/tutorial/est.html)

## Compare two continuous measurement models

Use a data frame named `continuous_items` with one row per respondent and numeric columns `a1` through `a4` and `b1` through `b4`. For a reproducible run, use the [continuous indicators with missing values](example-data.md#continuous-cfa-indicators). The example prespecifies a residual covariance for `a2` and `a4` to represent shared wording. The nested comparison tests that one restriction.

```r
library(lavaan)

# Model 1: two correlated factors, independent indicator residuals ----
model_continuous <- '
  domain_a =~ a1 + a2 + a3 + a4
  domain_b =~ b1 + b2 + b3 + b4
'
fit_continuous <- cfa(
  model_continuous,
  data = continuous_items,
  estimator = "MLR",
  missing = "fiml"
)
summary(fit_continuous, standardized = TRUE, fit.measures = TRUE)

# Model 2: the prespecified residual association ----
model_continuous_residual <- '
  domain_a =~ a1 + a2 + a3 + a4
  domain_b =~ b1 + b2 + b3 + b4
  a2 ~~ a4
'
fit_continuous_residual <- cfa(
  model_continuous_residual,
  data = continuous_items,
  estimator = "MLR",
  missing = "fiml"
)
summary(fit_continuous_residual, standardized = TRUE, fit.measures = TRUE)

# Descriptive comparisons keep both native objects ----
psymetrics::compare_model_fit(
  independent = fit_continuous,
  residual = fit_continuous_residual
)
```

Only when comparing standardized parameters and their intervals, add this view.

```r
psymetrics::compare_model_estimates(
  independent = fit_continuous,
  residual = fit_continuous_residual,
  standardized = "std.all"
)
```

The prespecified nested restriction here also permits a separate difference test.

```r
# Explicit test of the single nested restriction, with MLR correction ----
lavTestLRT(fit_continuous_residual, fit_continuous)
```

Check convergence, admissibility and parameter meaning before interpreting the tables or test. For incomplete indicators, inspect `lavInspect(fit_continuous, "coverage")` in the verification session. FIML can retain rows while pairs have different support. These two models share observed variables, cases, missing-data treatment, estimator and identification; the first is obtained by setting a2 ~~ a4 to zero in the second. Treat residual associations proposed from modification indices as exploratory and assess them on independent data. Ordinary comparisons between unrelated models, samples or outcomes do not inherit this justification. AIC/BIC can describe compatible likelihood models, but are not nested-model tests.

### Is the targeted discrepancy smaller?

When local fit of the prespecified item pair matters, compare the same Bentler residual across fits. The default divides the observed minus implied covariance by the product of the two observed standard deviations.

```r
lavResiduals(fit_continuous)$cov["a2", "a4"]
lavResiduals(fit_continuous_residual)$cov["a2", "a4"]
```

Freeing this covariance can absorb the discrepancy. That alone cannot establish its cause. Check the [other residuals and sample support](reporting-and-comparisons.md#choose-a-diagnostic-for-the-decision) before drawing conclusions.

## Interpretation and reporting

Report the adjusted test, chosen fit-index family, df and sample. The example compares standardized coefficients with their uncertainty. Present original-metric coefficients or residual evidence when the question calls for them. A df-zero model provides no global test of its substantive assumptions. The MLR table default is scaled; if an explicit robust fit-index alternative is requested, label it separately as described in [reporting-and-comparisons.md](reporting-and-comparisons.md).

For each model overview, use the native `summary()` with lavaan attached. Its optional standardized columns appear beside SEs and intervals for the original-metric estimates. For uncertainty on the standardized metric, use `standardizedSolution()` or the standardized psymetrics table.

Raw off-diagonal `~~` rows are covariances, even when psymetrics labels them “Correlation” in the known [issue #55](https://github.com/brianmsm/psymetrics/issues/55). Native parameter operators and metric take precedence over the display label.

## Sources and checked API

- [lavaan CFA](https://lavaan.ugent.be/tutorial/cfa.html) and [estimators/missingness](https://lavaan.ugent.be/tutorial/est.html): specification, MLR and supported likelihood handling.
- [lavaan Compendium, factor models](https://tdjorgensen.github.io/SEM-in-Ed-compendium/ch14.html): scale identification and measurement assumptions.
- [lavTestLRT documentation](https://search.r-project.org/CRAN/refmans/lavaan/html/lavTestLRT.html): estimator-specific difference tests.
- [psymetrics scope](https://brianmsm.github.io/psymetrics/): CFA/SEM reporting for supported lavaan objects.

Executed with lavaan 0.7.3 and psymetrics 0.5.0. A continuous ML case and native estimate/uncertainty checks are also included in the [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md).
