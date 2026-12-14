# Structural ESEM

Use [lavaan ESEM](https://lavaan.ugent.be/tutorial/efa.html) when a rotated measurement block enters a structural model. Establish the factor count and plausible cross-loadings first. Here two exploratory predictors jointly predict an observed outcome. All nine variables are continuous and complete, with independent cases and ML estimation. Use the [synthetic data](example-data.md#exploratory-predictors) or equivalent inputs with lavaan attached.

Both factors share one block so all eight indicators can load on each. Oblique geomin permits correlated predictors and favors simple loading patterns. Record the seed and random starts for rotation.

```r
esem <- '
  efa("predictors")*F1 + efa("predictors")*F2 =~
    a1 + a2 + a3 + a4 + b1 + b2 + b3 + b4
  y ~ F1 + F2
'
set.seed(217)
fit_esem <- sem(
  esem,
  data = responses,
  rotation = list("geomin", rstarts = 30)
)
summary(fit_esem, standardized = TRUE, fit.measures = TRUE)
```

Check estimation warnings, residuals, SEs and factor correlations. Read the full rotated pattern before naming predictors. Each path is conditional on the other rotated predictor. Repeat with other starts and a substantively plausible rotation when the axes are uncertain. Align order and signs by content before comparing coefficients. Equivalent fit can mask very different paths. If interpretation changes, report that sensitivity and defer claims about unique effects. Validate the exploratory structure independently.

## Sensitivity to a content target

If theory expects small cross-loadings across domains A and B, reuse the specification with a partial target. Rows follow indicator order in the block, columns follow factor order. Zeros guide rotation toward small loadings without fixing them. NA entries leave primary loadings untargeted.

```r
target <- cbind(
  F1 = c(rep(NA, 4), rep(0, 4)),
  F2 = c(rep(0, 4), rep(NA, 4))
)
set.seed(217)
fit_target <- sem(
  esem,
  data = responses,
  rotation = list("target", target = target)
)
summary(fit_target, standardized = TRUE, fit.measures = TRUE)
```

Compare the aligned pattern, factor correlation and conditional paths with geomin. Do not select the orientation by the significance of a preferred path.
