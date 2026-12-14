# Effect preparation and dependence

For two independent arms measuring the same construct on different scales, check group direction and the pooled SD interpretation. With one row per independent comparison in `arms`, calculate bias-corrected standardized mean differences using [escalc](https://wviechtb.github.io/metafor/reference/escalc.html).

```r
effects <- metafor::escalc(
  measure = "SMD",
  m1i = mean_treatment,
  sd1i = sd_treatment,
  n1i = n_treatment,
  m2i = mean_control,
  sd2i = sd_control,
  n2i = n_control,
  data = arms
)
```

Prefer a mean difference for a common meaningful unit. Check for SEs mislabeled as SDs, reversed scales, attrition and adjusted estimates. Paired changes require their covariance. Cluster trials need design-correct variances. For ratios synthesize on the log scale and exponentiate estimates and interval endpoints for display.

## When true effects are nested

The [school example](https://wviechtb.github.io/metadat/reference/dat.konstantopoulos2011.html) allows schools within districts to share a district effect. Here sampling errors are assumed independent. For a common control, replace the diagonal sampling model with the covariance matrix described below. Containment degrees of freedom reflect the limited district replication.

```r
schools <- metadat::dat.konstantopoulos2011
nested <- metafor::rma.mv(
  yi,
  vi,
  random = ~ 1 | district / school,
  data = schools,
  test = "t",
  dfs = "contain"
)
nested
```

With shared participants or controls, the random intercept alone cannot reconstruct sampling covariance. Check whether [vcalc](https://wviechtb.github.io/metafor/reference/vcalc.html) supports the actual clustering, measures and shared groups. Supply defensible correlations where required. Derive a sampling covariance matrix for `V` in the same row order as the effects, verify its diagonal and admissibility, and vary uncertain correlations over defensible values. If the covariance cannot be defended, consider one prespecified outcome per independent sample and state how the target changes. See [rma.mv](https://wviechtb.github.io/metafor/reference/rma.mv.html).
