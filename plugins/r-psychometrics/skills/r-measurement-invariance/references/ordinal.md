# Ordered multigroup CFA

A probit CFA models a continuous latent response for each ordered item. Its thresholds divide the response into categories. The response origin and scale are initially arbitrary in each group. Fixing them the same way in every successive model can inadvertently turn identification restrictions into equality hypotheses. Use `measEq.syntax()` to generate and inspect each model under the Wu–Estabrook identification and fit it with lavaan. `ID.fac = "std.lv"` handles factor scaling. `parameterization = "theta"` exposes the latent-response residual variances. [Wu and Estabrook (2016)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5458787/), [semTools syntax documentation](https://cran.r-project.org/web/packages/semTools/refman/semTools.html#measEq.syntax)

## Four-category sequence

The example uses `ordinal` from the [synthetic setup](example-data.md), with five items coded 1–4 in both groups. Verify category order and support before generating syntax. Under Wu–Estabrook, matching one threshold per item allows its intercept to be estimated in the nonreference group. Matching two allows its residual variance to be estimated there. Extra thresholds can then contribute testable restrictions. In the configural model, item intercepts and residual variances instead fix each response's origin and scale within group.

Use WLSMV for this example and keep the same parameterization, observations and group order in generation and fitting. All endogenous indicators are ordered, so use `ordered = TRUE`. The default listwise rule does not remove any rows here. For incomplete ordinal data, audit the resulting group samples and category coverage before proceeding. lavaan does not support FIML for this WLSMV workflow. [lavaan categorical-data tutorial](https://lavaan.ugent.be/tutorial/cat.html)

```r
library(lavaan)
library(semTools)

model <- "F =~ y1 + y2 + y3 + y4 + y5"
syntax_configural <- measEq.syntax(
  model,
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016"
)
cat(as.character(syntax_configural))
ord_configural <- cfa(
  as.character(syntax_configural),
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_configural, fit.measures = TRUE, standardized = TRUE)

syntax_thresholds <- measEq.syntax(
  model,
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016",
  group.equal = "thresholds"
)
cat(as.character(syntax_thresholds))
ord_thresholds <- cfa(
  as.character(syntax_thresholds),
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_thresholds, fit.measures = TRUE, standardized = TRUE)
```

## Loadings, intercepts and residuals

Proceed after checking the threshold model against its configural parent.

```r
syntax_metric <- measEq.syntax(
  model,
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016",
  group.equal = c("thresholds", "loadings")
)
cat(as.character(syntax_metric))
ord_metric <- cfa(
  as.character(syntax_metric),
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_metric, fit.measures = TRUE, standardized = TRUE)

syntax_scalar <- measEq.syntax(
  model,
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016",
  group.equal = c("thresholds", "loadings", "intercepts")
)
cat(as.character(syntax_scalar))
ord_scalar <- cfa(
  as.character(syntax_scalar),
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_scalar, fit.measures = TRUE, standardized = TRUE)

syntax_strict <- measEq.syntax(
  model,
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016",
  group.equal = c("thresholds", "loadings", "intercepts", "residuals")
)
cat(as.character(syntax_strict))
ord_strict <- cfa(
  as.character(syntax_strict),
  data = ordinal,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_strict, fit.measures = TRUE, standardized = TRUE)

lavTestLRT(
  ord_configural,
  ord_thresholds,
  ord_metric,
  ord_scalar,
  ord_strict
)
```

Run adjacent tests as fits become available. The invariant synthetic fixture can still flag an intercept comparison because of sampling variation. Inspect where the fit changes and the magnitude of the discrepancies before drawing a conclusion. WLSMV uses an adjusted nested difference test, including when a step changes the identification constraints. Check the actual restrictions, admissibility and nesting. With this polytomous setup, a supported scalar model provides a common origin and unit for latent mean contrasts. Comparing observed category means is a separate estimand that can be affected by unequal uniqueness variances. [semTools invariance examples](https://cran.r-project.org/web/packages/semTools/refman/semTools.html#measEq.syntax), [Tse, Lai, and Zhang (2024)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11133089/)

## Fewer categories

With two thresholds per item (three categories), both equality restrictions can be used up setting the item response scales, leaving no separate threshold-only test for those items. With binary items, a single cut cannot anchor both location and scale. The semTools binary example tests thresholds, loadings and intercepts jointly against the baseline. Independent threshold-only, intercept-only and residual-only equality tests from the four-category sequence are unavailable. For binary latent mean comparisons, justify the additional item-scale restrictions, such as equal uniquenesses on invariant anchors in an identified strict or partial strict model. For mixed numbers of categories, inspect the restrictions and testable df by item before interpreting the joint step. [semTools identification details](https://cran.r-project.org/web/packages/semTools/refman/semTools.html#measEq.syntax), [Wu and Estabrook (2016)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5458787/), [Tse, Lai, and Zhang (2024)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11133089/)

## Partial threshold invariance

To reproduce this branch, use `ordinal_shifted` in place of `ordinal` and fit through `ord_thresholds` on those rows. The fixture changes `y5`'s middle threshold. Releasing it leaves two common thresholds for that item. Verify that the generated syntax retains the response-scale anchors. Carry the confirmed exception into later stages and recheck identification before interpreting a factor mean.

```r
syntax_partial_thresholds <- measEq.syntax(
  model,
  data = ordinal_shifted,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  ID.fac = "std.lv",
  ID.cat = "Wu.Estabrook.2016",
  group.equal = "thresholds",
  group.partial = "y5|t2"
)
cat(as.character(syntax_partial_thresholds))
ord_partial_thresholds <- cfa(
  as.character(syntax_partial_thresholds),
  data = ordinal_shifted,
  group = "group",
  group.label = c("A", "B"),
  ordered = TRUE,
  parameterization = "theta",
  estimator = "WLSMV"
)
summary(ord_partial_thresholds, fit.measures = TRUE, standardized = TRUE)

lavTestLRT(
  ord_configural,
  ord_partial_thresholds,
  ord_thresholds
)
```
