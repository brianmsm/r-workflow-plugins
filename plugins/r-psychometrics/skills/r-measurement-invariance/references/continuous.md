# Continuous multigroup CFA

Use a common mean structure and scaling convention across models. With `std.lv = TRUE`, the configural model fixes factor variances to one and factor means to zero separately in each group. Loading equality sets a common unit and allows the factor variance to vary outside the reference group. Loading and intercept equality set a common origin and allow latent means to vary outside the reference group. Residual invariance tests equality of the modeled uniqueness variances. Add `"residual.covariances"` separately if equality of modeled residual covariances is part of the hypothesis. [lavaan multiple-groups tutorial](https://lavaan.ugent.be/tutorial/groups.html), [lavaan options](https://cran.r-project.org/web/packages/lavaan/refman/lavaan.html#lavOptions)

## Full invariance sequence

The example uses `continuous` from the [synthetic setup](example-data.md), with complete numeric items `y1`–`y5` and group A as reference. MLR provides robust SEs and a scaled test. Use one missing-data strategy across the sequence. The default listwise rule retains all rows here. For an incomplete continuous study consider FIML with a defensible missingness/model argument, and verify the actual observations and variables used. Review each model before fitting the next.

```r
library(lavaan)

model <- "F =~ y1 + y2 + y3 + y4 + y5"
configural <- cfa(
  model,
  data = continuous,
  group = "group",
  group.label = c("A", "B"),
  estimator = "MLR",
  meanstructure = TRUE,
  std.lv = TRUE
)
summary(configural, fit.measures = TRUE, standardized = TRUE)

metric <- cfa(
  model,
  data = continuous,
  group = "group",
  group.label = c("A", "B"),
  estimator = "MLR",
  meanstructure = TRUE,
  std.lv = TRUE,
  group.equal = "loadings"
)
summary(metric, fit.measures = TRUE, standardized = TRUE)

scalar <- cfa(
  model,
  data = continuous,
  group = "group",
  group.label = c("A", "B"),
  estimator = "MLR",
  meanstructure = TRUE,
  std.lv = TRUE,
  group.equal = c("loadings", "intercepts")
)
summary(scalar, fit.measures = TRUE, standardized = TRUE)
```

## Residual invariance and comparisons

With a supported scalar model, the estimate and interval for group B's `F ~ 1` are on the group A reference scale. With more than two groups, comparing two nonreference means requires a contrast using their joint uncertainty. Keep factor means/variances unconstrained unless their equality is the separate hypothesis of interest.

```r
strict <- cfa(
  model,
  data = continuous,
  group = "group",
  group.label = c("A", "B"),
  estimator = "MLR",
  meanstructure = TRUE,
  std.lv = TRUE,
  group.equal = c("loadings", "intercepts", "residuals")
)
summary(strict, fit.measures = TRUE, standardized = TRUE)

lavTestLRT(configural, metric, scalar, strict)
```

Read each difference row against the preceding model in df order. When working interactively, run each adjacent test once its fits are ready. With ordinary ML and standard tests, use the standard difference test. See [comparison checks](diagnostics.md#compare-the-same-models-on-the-same-sample). [lavaan difference test documentation](https://cran.r-project.org/web/packages/lavaan/refman/lavaan.html#lavTestLRT)

## Partial intercept invariance

Read the [partial invariance checks](diagnostics.md#justify-a-partial-model). To reproduce this branch, use `continuous_shifted` in place of `continuous` and fit through `scalar` on those rows. The example releases the `y5` intercept because the fixture changes exactly that item. The other four items retain their common loadings and intercepts. Compare partial to both its less restricted parent and its full scalar counterpart using the same data.

```r
partial_scalar <- cfa(
  model,
  data = continuous_shifted,
  group = "group",
  group.label = c("A", "B"),
  estimator = "MLR",
  meanstructure = TRUE,
  std.lv = TRUE,
  group.equal = c("loadings", "intercepts"),
  group.partial = "y5~1"
)
summary(partial_scalar, fit.measures = TRUE, standardized = TRUE)

lavTestLRT(metric, partial_scalar, scalar)
```
