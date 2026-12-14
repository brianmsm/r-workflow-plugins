# Convert once, report on the intended scale

## Choose by the input

- From group counts, means or correlations, check [escalc](https://wviechtb.github.io/metafor/reference/escalc.html) for the measure, bias correction and sampling variance. See [independent arms](effects.md). An adjusted estimate and a crude reconstruction may answer different questions.
- From medians and quantiles, [conv.fivenum](https://wviechtb.github.io/metafor/reference/conv.fivenum.html) can **estimate** means and SDs under distributional assumptions. Keep the provenance and assess sensitivity before combining with measured moments.
- For a nonlinear change of metric with a known sampling variance, [conv.delta](https://wviechtb.github.io/metafor/reference/conv.delta.html) gives an approximation. Prefer a supported measure-specific variance when available. Do not transform a variance as though it were a point estimate.

## Reported ratios with 95% log-Wald limits

These illustrative rows have positive ratios and symmetric limits **on the log scale**. [conv.wald](https://wviechtb.github.io/metafor/reference/conv.wald.html) transforms the estimate and limits before recovering the sampling variance. Confirm the level and construction. Profile, exact and bootstrap intervals do not justify this inversion.

```r
library(metafor)

reported <- tibble::tibble(
  ratio = c(2, 1.5),
  lower = c(1, 0.75),
  upper = c(4, 3)
)

log_ratios <- conv.wald(
  out = ratio,
  ci.lb = lower,
  ci.ub = upper,
  transf = log,
  data = reported
)
log_ratios
```

For an intercept-only synthesis of log ratios use `predict(fit, transf = exp)` to return the estimate and limits in ratio units. The exponentiated log-scale mean is a geometric summary. It need not equal the arithmetic mean across settings.

## Correlations and reader-facing results

For illustration use the unadjusted subset of the [Molloy data](https://wviechtb.github.io/metadat/reference/dat.molloy2014.html), assuming independent samples. Confirm comparable measurements and effect direction in an actual review.

```r
library(metafor)

studies <- dat.molloy2014 |>
  dplyr::filter(controls == "none")
correlations <- escalc(measure = "ZCOR", ri = ri, ni = ni, data = studies)
synthesis <- rma(yi, vi, data = correlations, test = "knha")
predict(synthesis, transf = transf.ztor)
```

The [prediction method](https://wviechtb.github.io/metafor/reference/predict.rma.html) back-transforms the fitted mean and both sets of limits. Interpret this as the correlation corresponding to the mean Fisher z. For exact reporting use these returned values with `r-statistical-tables` when available. `coef(summary(synthesis))` gives the coefficient table on the **model scale**. Never back-transform already converted limits.

For interactive review, leave one direct [forest.rma](https://wviechtb.github.io/metafor/reference/forest.rma.html) call after the fit. It draws on the current graphics device.

```r
forest(
  synthesis,
  slab = paste(studies$authors, studies$year),
  atransf = transf.ztor,
  xlab = "Correlation (r)"
)
```

Here `atransf` changes labels and annotations while positions remain on Fisher z. Check study alignment after exclusions. To transform coordinates instead, use `transf` and set the reference line in the resulting units. For log ratios the null is zero on the log scale and one on the ratio scale.

For batch validation, open a temporary PDF in the test session and inspect it after closing the device. Keep that setup outside the analysis. For a requested PDF alone, place the same call between `pdf("forest.pdf", width = 8, height = 7)` and `dev.off()`. If both display and export are requested, [`dev.copy2pdf(file = "forest.pdf")`](https://stat.ethz.ch/R-manual/R-devel/library/grDevices/html/dev2.html) can copy the current screen plot when the device records graphics. Inspect the exported layout. Use `r-research-visualization` for legibility when available.
