# Basic Structural and Path Models

Use for conventional single-level observed-path or confirmatory latent-variable SEM. The applied research question determines covariates, temporal ordering and the target association. A path diagram or statistically nonzero indirect effect does not identify a causal mechanism.

For a conceptual, specification or results figure, see [path-diagrams.md](path-diagrams.md).

## Observed-path example

Suppose access to a resource predicts preparation and a later score. Use a data frame named `practice_data` with one row per independent unit and numeric columns `access`, `preparation` and `score`. The [observed-path example data](example-data.md#observed-path-data) supply these inputs and the additional mediator used below. This model is saturated, with zero degrees of freedom. Interpret its coefficients as a statistical decomposition on the specified linear scale.

The examples use MLR to demonstrate robust coefficient uncertainty; this is a method choice, not a universal estimator recommendation. Their synthetic data are complete, so the fits leave missing-data handling at lavaan's default.

```r
library(lavaan)

model_path <- '
  preparation ~ a*access
  score ~ b*preparation + direct*access
  indirect := a*b
  total := direct + a*b
'
fit_path <- sem(
  model_path,
  data = practice_data,
  estimator = "MLR"
)
summary(fit_path, ci = TRUE)
```

The default interval for these defined parameters uses first-order delta uncertainty. See [inference for derived effects](indirect-effects-inference.md) to choose and verify an interval for a product, difference or conditional slope. If actual responses are incomplete, choose and justify a supported missing-data strategy; do not add FIML to this complete-data example. Keep likelihood or scaling options used to reproduce a source local to that comparison unless they also serve the next analysis.

## Several routes from the same exposure to the same outcome

Add `practice` to examine its role between access, preparation and the later score. Use the same complete rows of `practice_data`, now including the numeric column `practice`. In the linear additive model, trace each directed route once and define its contribution on the same outcome scale per unit of access. The [observed-path example data](example-data.md#observed-path-data) provide all four columns.

```r
library(lavaan)

practice_model <- '
  preparation ~ a1*access
  practice ~ a2*access + d*preparation
  score ~ direct*access + b1*preparation + b2*practice

  via_preparation := a1*b1
  via_practice := a2*b2
  via_both := a1*d*b2
  indirect := via_preparation + via_practice + via_both
  total := direct + indirect
  difference := via_preparation - via_practice
'
practice_fit <- sem(practice_model, data = practice_data, estimator = "MLR")
summary(practice_fit, ci = TRUE)
```

Here the contrast compares the two single-mediator routes. To compare *all* routes through preparation with the practice-only route, the target would also include `via_both` on the preparation side. Specify that choice before inspecting the estimates. A purely parallel model omits the between-mediator regression and its serial product. Decide separately whether the parallel mediators have residual covariance. Estimating the contrast within the same fit preserves the covariance between the products. Separate significance decisions for the two paths do not test their difference. [Preacher and Hayes (2008)](https://doi.org/10.3758/BRM.40.3.879)

With the same complete rows, the one-mediator indirect estimate combines `via_preparation` and `via_both`. Its direct estimate combines the expanded model's `direct` and `via_practice`. The total estimate is shared. These point-estimate identities follow from the recursive linear equations. The expanded model uses an additional observed response, which rules out a likelihood-ratio comparison of the two fits.

## Confirmatory latent SEM example

Use a data frame named `latent_data` with one row per independent unit, a numeric `predictor`, and numeric indicators `m1` through `m3` and `y1` through `y3`. The [latent SEM example data](example-data.md#latent-sem-data) supply these inputs. This example accounts for measurement error in two separately specified factors. It remains a linear single-group model with no cross-loadings or correlated indicator residuals. Marker indicators set the factor scales; structural coefficient units follow those scales. With `std.lv = TRUE` in other structural models, endogenous latent residual variances, not necessarily total variances, can be the scaling quantities.

```r
library(lavaan)

model_latent_path <- '
  middle =~ m1 + m2 + m3
  result =~ y1 + y2 + y3
  middle ~ a*predictor
  result ~ b*middle + direct*predictor
  indirect := a*b
  total := direct + a*b
'
fit_latent_path <- sem(
  model_latent_path,
  data = latent_data,
  estimator = "MLR"
)
psymetrics::model_fit(fit_latent_path)
psymetrics::model_estimates(fit_latent_path, standardized = "std.all")
```

In a real study, defend the measurement specification before interpreting structural relations. Distinguish measurement misspecification from structural misspecification. The default `fixed.x = TRUE` treats the fully observed predictor as fixed. Inspect case deletion and reconsider the model assumptions if exogenous values are missing. A cluster ID is not just another covariate that repairs dependent observations.

The latent example reports standardized structural effects with their uncertainty. If the analysis needs effects in the original metric, use `psymetrics::model_estimates(fit_latent_path)` for that table. Use `std.nox` when standardizing effects while keeping observed exogenous variables in their original units. The latent and observed examples use different samples and variables. Nested difference tests and likelihood criteria require compatible fits to the same observed data.

For explained variation in the two latent outcomes, inspect `lavInspect(fit_latent_path, "rsquare")[c("middle", "result")]`. When a measurement block is suspect, use the [local diagnostics](reporting-and-comparisons.md#choose-a-diagnostic-for-the-decision) before interpreting a structural relation.

## Interpretation limits

Causal mediation additionally needs an appropriate design, temporal order and assumptions about confounding, selection and measurement. Cross-sectional associations alone do not supply these. Avoid claiming that a significant a*b explains how an intervention works.

When an observed moderator changes a path, evaluate that path at stated moderator values before forming its product or contrast. The [derived-effects reference](indirect-effects-inference.md) covers a linear example. Nonlinear links, categorical outcomes, latent interactions and multilevel processes require identification and uncertainty procedures appropriate to their scale and design. A direct path compatible with zero is insufficient evidence for complete mediation or practical equivalence. An equivalence claim requires justified bounds and a corresponding inferential procedure. Factor-score regression is not numerically or inferentially equivalent to the latent model.

## Sources and checked API

- [lavaan mediation](https://lavaan.ugent.be/tutorial/mediation.html): labeled parameters, derived quantities and delta-method inference.
- [lavaan SEM example](https://lavaan.ugent.be/tutorial/sem.html): native measurement/structural model specification.
- [lavaan estimators](https://lavaan.ugent.be/tutorial/est.html): MLR, missingness and bootstrap distinctions.
- [Maxwell and Cole (2007)](https://doi.org/10.1037/1082-989X.12.1.23): bias in cross-sectional analyses of longitudinal mediation.
- [psymetrics parameter reporting](https://brianmsm.github.io/psymetrics/reference/model_estimates.html): supported extraction.

Executed with lavaan 0.7.3 and psymetrics 0.5.0. The [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md) checks observed-path slopes against native linear regressions and the indirect estimate/SE against an explicit delta calculation; it does not validate a causal claim.
