# Converting scores between forms

## IRT score conversion

Use [the two separate 2PL fits](calibrations.md#separate-calibrations) and [the X-to-Y link](../SKILL.md#choose-a-route). The **score lookup goes from Y to X**. In `equateIRT::score(sl)`, `Y` contains the supplied scores and `X.as.Y` contains the corresponding X totals computed with X items expressed on Y's trait metric. For X score inputs, fit the opposite link and verify the new columns.

Both example totals include all 20 items. Use true-score equating (TSE) to match expected totals at the same ability. Use observed-score equating (OSE) to match percentiles of model-implied observed totals in a specified population.

Suppose the reporting population is 75% X and 25% Y. With this link and standard-normal quadrature in equateIRT 2.5.2, **`w` weights Y**. Here `w = 1` uses the distribution on the second form's metric and `w = 0` uses X's distribution mapped to Y. Check the input column and both endpoints before assigning the mixture. Equal weights can hide a reversal. [equateIRT scoring](https://cran.r-project.org/web/packages/equateIRT/equateIRT.pdf)

```r
points <- c(5, 10, 15)
tse <- equateIRT::score(
  sl,
  method = "TSE",
  scores = points,
  anchor.type = "internal"
)
tse
ose <- equateIRT::score(
  sl,
  method = "OSE",
  scores = points,
  anchor.type = "internal",
  w = 0.25
)
ose
```

Check the direction independently with [expected test scores](https://philchalmers.github.io/mirt/docs/reference/expected.test.html). At `tse$theta`, `expected.test(fit_y, matrix(tse$theta))` should recover the inputs. On X's original metric, `expected.test(fit_x, matrix((tse$theta - sl$B) / sl$A))` should recover the converted scores. The table's `StdErr` describes uncertainty in the conversion.

Justify the mixture and check sensitivity. For external anchors verify the scored item list explicitly. In this implementation `anchor.type = "external"` excludes all common items, including common items omitted from the link.

## Observed totals and an internal anchor

This route uses paired total and anchor scores within each group. It needs no IRT fits. Check that the anchor predicts each total, the groups overlap on the anchor, and the adjustment assumptions are credible. Use Tucker for a linear relation under stable total-on-anchor regressions and residual variances. Frequency estimation relies on transportable conditional score distributions and enough support within anchor levels.

Use [the complete binary forms](calibrations.md#two-forms). Incomplete responses require an explicit scoring and eligibility rule before tabulation. Use possible score ranges even when extremes are unobserved. [Equate](https://cran.r-project.org/web/packages/equate/equate.pdf) converts the first argument to the second. For 75% X and 25% Y use `ws = 0.25` because Y is the first argument.

```r
fx <- equate::freqtab(
  cbind(rowSums(x), rowSums(x[, anchors])),
  scales = list(0:20, 0:9)
)
fy <- equate::freqtab(
  cbind(rowSums(y), rowSums(y[, anchors])),
  scales = list(0:20, 0:9)
)
linear <- equate::equate(fy, fx, type = "linear", method = "tucker", ws = 0.25)
percentile <- equate::equate(
  fy,
  fx,
  type = "equipercentile",
  method = "frequency estimation",
  ws = 0.25
)
linear$conc
percentile$conc
```

Here `scale` is Y and `yx` is the X equivalent. Separate synthetic population proportions from survey weights. Inspect sparse cells, smoothing sensitivity and uncertainty under the sampling design.

For either route, check monotonicity, supported tails, reverse mapping and consequences at decision thresholds. In this example Tucker maps 20 above 20. Flag unsupported values and document any operational rounding or bounding rule before applying it. Preserve the unrounded table.
