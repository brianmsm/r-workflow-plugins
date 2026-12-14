# Model-Based Reliability

Use for a conventional single-group CFA and a unit-weighted sum of one factor's indicators. Reliability of factor scores, an arbitrary total across distinct domains, hierarchical omega and test-retest stability are different targets.

## Decide whether the model supports the score

Assess the factor definition, estimation warnings, admissibility and relevant global and local fit in your inspection session. A converged, admissible solution can still misrepresent the score. A runtime `if` over fit flags cannot make that judgment and may leave an older coefficient in memory when skipped.

When given an existing fit, reuse the relevant model evidence. If it has not been reviewed, start with `summary(fit, standardized = TRUE, fit.measures = TRUE)`. Use `lavResiduals(fit, output = "table")` to screen for local discrepancies. If the table omits a pair relevant to the score or rounds away a difference you need to interpret, inspect that entry in `lavResiduals(fit)$cov`. Check the loadings, residual associations and score definition together. Show a discrepancy that changes the interpretation.

For a supported score, briefly state the basis for using the model beside the direct `compRelSEM()` call. If the evidence rules it out, explain the specific limitation and leave any useful future call commented. If evidence is pending, defer the coefficient. Never fill a table with placeholder estimates.

For a simple factor structure, `simplify = -1` in semTools 0.5.10 gives a compact estimate for one factor or named coefficients for multiple factors. Check the installed version and use its native display if this option is unavailable. The display choice is independent of the variance denominator and score scale. If the common model sample size is missing from the preceding output, show `nobs(fit)` once alongside the named coefficients. If different scores use different samples, identify the contributing cases for each.

For table or plot inputs, `simplify = TRUE` in the same version returns a numeric vector when there is one composite or one group, and a data frame when there are multiple composites and multiple groups. Check the class and preserve the composite and group labels, which can be in names or row names. Identify the intended sum or subscale and its variance denominator.

## Declare the metric and assumptions

For a unidimensional congeneric measurement model, the common variance of the sum is the sum of all elements of Lambda Phi Lambda-transpose. A model-implied denominator also includes residual variances and any modeled residual covariances. Correlated residuals are not automatically reliable trait variance.

By default, `semTools::compRelSEM()` computes a congeneric coefficient with an observed covariance denominator (`tau.eq = FALSE`, `obs.var = TRUE`). Set `obs.var = FALSE` for the model-implied denominator. The choice matters under misspecification. Do not mix standardized loadings with raw residual variances or silently compute a coefficient from a nonadmissible model.

For ordinal indicators, `ord.scale = TRUE` targets the observed category-score composite using the Green-Yang correction. `ord.scale = FALSE` concerns the underlying continuous responses. Those values need not match. The observed ordinal route does not validate arbitrary unequal category weights; the example uses consecutive category scores and equal item weights. The current function does not support a composite mixing continuous and ordinal indicators.

An observed category-score sum specifies the score metric. It leaves the variance denominator open. Explain whether total variance comes from the observed data or the restricted measurement model. Use one justified combination unless comparing definitions is itself the question. The examples contrast choices using lavaan's default first-loading marker. For ordered indicators, `ordered = TRUE` selects WLSMV automatically.

## Continuous indicators

Use an admissible single-factor fit or fit the model below to `reliability_continuous`, with one row per independent respondent and columns `q1`–`q6`. To reproduce both examples, use the [congeneric item data](example-data.md#congeneric-indicators).

```r
library(lavaan)

# Congeneric CFA for the continuous unit-weighted sum ----
model_reliability <- 'trait =~ q1 + q2 + q3 + q4 + q5 + q6'
fit_reliability_continuous <- cfa(
  model_reliability,
  data = reliability_continuous
)
summary(fit_reliability_continuous, standardized = TRUE, fit.measures = TRUE)

# The loadings align with the key and the residuals support the one-factor sum.
semTools::compRelSEM(fit_reliability_continuous, simplify = -1)
```

Sensitivity to the model-implied denominator, only when relevant.

```r
semTools::compRelSEM(
  fit_reliability_continuous,
  obs.var = FALSE,
  simplify = -1
)
```

## Ordered indicators

Use `reliability_ordinal` containing only the six ordered items, with consecutive scores in instrument order. The [same preparation](example-data.md#congeneric-indicators) supplies a four-category version to illustrate reliability on the observed score and latent-response scales.

```r
library(lavaan)

model_reliability_ordinal <- 'trait =~ q1 + q2 + q3 + q4 + q5 + q6'
fit_reliability_ordinal <- cfa(
  model_reliability_ordinal,
  data = reliability_ordinal,
  ordered = TRUE
)
summary(fit_reliability_ordinal, standardized = TRUE, fit.measures = TRUE)

# Ordered thresholds and coherent loadings support the observed-score sum here.
semTools::compRelSEM(fit_reliability_ordinal, simplify = -1)
```

Different target on the latent-response scale, only when relevant.

```r
semTools::compRelSEM(
  fit_reliability_ordinal,
  ord.scale = FALSE,
  simplify = -1
)
```

The example reports point estimates. `compRelSEM()` does not automatically provide confidence intervals. A bootstrap or other validated interval procedure must refit the measurement model, respect the sampling unit and account for failed/nonadmissible resamples; it is not supplied by treating alpha's interval as an omega interval. Point estimates should be labeled as such.

For multiple domains, report subscale-specific coefficients when those are the intended scores. A total-score coefficient needs its own substantive interpretation and composite definition. A high coefficient cannot resolve a misspecified factor model or justify causal use of a score.

## Sources and checked API

- [semTools compRelSEM](https://simsem.r-universe.dev/semTools/doc/manual.html#compRelSEM): coefficient targets, denominator choice, ordinal-scale correction and output forms.
- [Green and Yang (2009), Reliability of summed item scores using structural equation modeling](https://doi.org/10.1007/s11336-008-9099-3): observed ordinal score reliability.
- [McNeish (2018)](https://doi.org/10.1037/met0000144): model assumptions and reliability alternatives.
- [lavaan categorical estimation](https://lavaan.ugent.be/tutorial/cat.html): the ordinal measurement model.

Executed with semTools 0.5.10 and lavaan 0.7.3. The [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md) separates direct covariance-formula checks from the ordinal correction's API execution.
