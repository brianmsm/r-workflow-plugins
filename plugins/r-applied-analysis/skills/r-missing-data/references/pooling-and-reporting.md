# Pool scalar estimates

## Ordinary regressions

Use the `imputations` object from the [editable example](imputation-specification.md#editable-example). Fit the same formula and coding to each completed dataset. During verification, check for residual missingness and confirm that all fits use the intended eligible rows. `pool()` uses the coefficient and SE extractors for the fitted class (here provided by `broom`). Verify term alignment, the complete-data df and the variance estimator against the native fits. The examples use native model-based variances.

```r
score_fits <- with(
  imputations,
  lm(score ~ group + baseline)
)
score_pool <- pool(score_fits)
summary(score_pool, conf.int = TRUE)
```

```r
event_fits <- with(
  imputations,
  glm(event ~ group + baseline, family = binomial())
)
event_pool <- pool(event_fits)
summary(event_pool, conf.int = TRUE)
summary(event_pool, conf.int = TRUE, exponentiate = TRUE)
```

In the logistic example, the Program coefficient is an adjusted log odds ratio for event = 1. The exponentiated display transforms the pooled coefficient and its interval endpoints into an odds ratio and interval. The SE and test statistic still refer to the log scale. Handle rank deficiency, separation, inconsistent coefficient definitions or failed fits before pooling. A change of covariance or extraction method can change the pooled uncertainty. [mice pooling reference](https://amices.org/mice/reference/pool.html)

## Variance and degrees of freedom

For `m > 1` proper imputations, combine estimates of the same scalar estimand `Q_i` and its complete-data sampling variances `U_i`. Rubin's rules give

```text
Qbar = mean(Q_i)
Ubar = mean(U_i)
B    = var(Q_i)
T    = Ubar + (1 + 1/m) * B
```

Use `sqrt(T)` for the pooled SE and the pooled df for the t interval around `Qbar`. `Ubar` reflects sampling variance within imputations. `B` reflects variation of estimates across imputations. `B / m` accounts for estimating the pooled effect using finitely many imputations. `pool()` uses the Barnard–Rubin adjustment with the complete-data df. Inspect `dfcom` and `df` in the pooled result. Pass an explicit `dfcom` if the extractor cannot supply the appropriate complete-data value. In these ordinary fits the complete-data convention is residual df, based on the completed sample and fitted model rank. Revisit any unexpected large-sample fallback. [Barnard and Rubin (1999)](https://doi.org/10.1093/biomet/86.4.948), [mice pooling reference](https://amices.org/mice/reference/pool.html)

```r
summary(score_pool, type = "all")
```

For a supported linear contrast, pass the `mira` object returned by `with()` directly to `emmeans()`. It combines the fitted coefficients and covariance matrices using Rubin's rules and adjusts the degrees of freedom. Here compare Program at baseline 11 with Control at baseline 10 using the additive score model. Display the grid to see the profile order before assigning contrast weights.

```r
library(emmeans)

profile_grid <- emmeans(
  score_fits,
  ~ group * baseline,
  at = list(baseline = c(10, 11))
)
profile_grid

# Grid order: Control at 10, Program at 10, Control at 11, Program at 11.
profile_contrast <- profile_grid |>
  contrast(list("Program at 11 minus Control at 10" = c(-1, 0, 0, 1))) |>
  summary(infer = c(TRUE, TRUE))
profile_contrast
```

The example's contrast is linear on the score scale, so contrasting the pooled model agrees with pooling the same contrast from each fit. For another scalar estimand, obtain its estimate and corresponding variance on the intended scale in each imputation and use `mice::pool.scalar()` or `mice::pool.table()` with the appropriate complete-data degrees of freedom. Verify agreement with the per-fit estimand before using a pooled-grid calculation for a nonlinear target. See [emmeans support for pooled models](https://rvlenth.github.io/emmeans/articles/models.html#group-i--multiple-models-via-imputation-or-averaging) and [mice scalar pooling](https://amices.org/mice/reference/pool.scalar.html).

## Report

Report the eligible, observed and complete-case counts relevant to each model. State the assumed mechanism, imputation models and auxiliaries, number of imputations and iterations, diagnostic findings, exact substantive model, parameter scale, pooled SE or interval, and sensitivity results. Include the fraction of missing information for primary estimates when it informs precision. If comparing tentative strategies, show whether their analysis samples and target quantities are comparable.

Use the pooled results as the input to `r-statistical-tables` for a publication table. For a sensitivity figure, pass the pooled estimates and interval endpoints for each scenario to `r-research-visualization`.

Use completed datasets to diagnose imputations and fit models. Stacking them as independent observations or averaging values across imputations changes the inference and misses the between-imputation contribution. Pooling each p-value or each interval endpoint likewise fails to propagate the required uncertainty. Joint tests, model comparisons and pooled fit indices need their own procedures.
