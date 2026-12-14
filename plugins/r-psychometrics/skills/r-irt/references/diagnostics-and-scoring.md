# Diagnostics and scoring

Use an identified, converged single-group fit from [model fitting](models.md). The examples use complete synthetic response matrices. The default fit display includes a full-pattern G² test, whose asymptotic reference can be unreliable with sparse response patterns. The blocks below use limited-information tests. For a fitted alternative such as Rasch or GPCM, apply the corresponding binary or ordered diagnostics before interpreting it or scoring. [Cai and Hansen (2013)](https://doi.org/10.1111/j.2044-8317.2012.02050.x).

## Binary fit

Use M2 for binary responses. Fit and item diagnostics are named for follow-up inspection. Keep Holm adjustment explicit when screening the full item set.

```r
global_2pl <- M2(fit_2pl, type = "M2")
global_2pl
items_2pl <- itemfit(fit_2pl, fit_stats = "S_X2", p.adjust = "holm")
items_2pl
q3_2pl <- residuals(fit_2pl, type = "Q3")
plot(fit_2pl, type = "infoSE")
scores_2pl <- fscores(fit_2pl, method = "EAP", full.scores.SE = TRUE)
head(scores_2pl)
```

## Ordered fit

Use C2 for the ordered-category fit. Inspect the item trace from model fitting alongside these diagnostics.

```r
global_grm <- M2(fit_grm, type = "C2")
global_grm
items_grm <- itemfit(fit_grm, fit_stats = "S_X2", p.adjust = "holm")
items_grm
q3_grm <- residuals(fit_grm, type = "Q3")
plot(fit_grm, type = "infoSE")
scores_grm <- fscores(fit_grm, method = "EAP", full.scores.SE = TRUE)
head(scores_grm)
```

## Interpret fit and handle infeasible diagnostics

- **Global fit.** Report the limited-information statistic used, degrees of freedom, p-value, and relevant residual or approximate fit summaries. The output column named `M2` also holds C2 when requested. M2* uses collapsed margins and can run out of degrees of freedom on short polytomous forms. C2 retains more marginal information and can be feasible in that case. If the requested test fails or lacks usable degrees of freedom, report the reason and rely on available residual, item, and substantive evidence with an explicit limit on the global-fit assessment. Check missingness and observed coverage of the relevant margins in incomplete data. Interpret fit in context of sample size, response structure, and intended use. [mirt M2 reference](https://philchalmers.github.io/mirt/docs/reference/M2.html), [Maydeu-Olivares and Joe (2006)](https://doi.org/10.1007/s11336-005-1295-9), [Cai and Monroe (2014)](https://cresst.org/publication/a-new-statistic-for-evaluating-item-response-theory-models-for-ordinal-data/).
- **Item fit.** For S-X², check degrees of freedom, sparse or pooled cells, the RMSEA and adjusted p-values alongside category curves. An unavailable item result limits what can be said about that item. S-X² requires complete response patterns. `na.rm = TRUE` drops incomplete rows for this diagnostic. Use it only with a defensible complete-case sensitivity analysis and report its denominator separately from calibration. An alternative supported with missing responses needs its own justification and interpretation. Investigate flags against content and residuals before deciding whether to retain or revise an item. [mirt item fit reference](https://philchalmers.github.io/mirt/docs/reference/itemfit.html), [Orlando and Thissen (2000)](https://doi.org/10.1177/01466216000241003), [Kang and Chen (2008)](https://doi.org/10.1111/j.1745-3984.2008.00071.x).
- **Local dependence.** Q3 correlates item residuals after conditioning on estimated trait scores. Inspect the off-diagonal distribution, notably pairs with unusually high positive residual correlations relative to other pairs. Consider common material, redundant wording, scoring dependencies, and multidimensionality. The baseline can be negative, and a single cutoff cannot account for test length, sample size, and category structure. If a formal threshold is needed, calibrate it for the fitted design and scoring method, for example by simulating and refitting under the model. [mirt residuals reference](https://philchalmers.github.io/mirt/docs/reference/residuals-method.html), [Christensen, Makransky, and Horton (2017)](https://doi.org/10.1177/0146621616677520).

## Interpret information and score uncertainty

The information plot shows where the items jointly give precision and where the curve `1 / sqrt(I(theta))` indicates greater conditional measurement error. Choose the trait range from the intended use and inspect individual contributions with `itemplot(fit, item, type = "info")` when needed. For a planned subset, use test information for the administered items. Dependence or misspecification can make model-implied precision optimistic. [Test information reference](https://philchalmers.github.io/mirt/docs/reference/testinfo.html), [item information reference](https://philchalmers.github.io/mirt/docs/reference/iteminfo.html).

Check the figure's class before styling or saving. In mirt 1.48 the static `plot(fit, type = "infoSE")` and `itemplot(fit, item, type = "trace")` return lattice `trellis` objects. For the exported figure, set the trait range with `theta_lim` and print the object explicitly inside the graphics device or a rendering function. For an audience that needs to read information and conditional SE independently, use native `type = "info"` and `type = "SE"` displays on the same trait range, labeling their different vertical scales. Category traces use probability on 0–1. If a custom figure is needed, use `probtrace()`, `iteminfo()` or `testinfo()` for its values. Compare across items or groups on a defensible shared calibration. [Test plots](https://philchalmers.github.io/mirt/docs/reference/plot-method.html), [item plots](https://philchalmers.github.io/mirt/docs/reference/itemplot.html).

`F1` is the EAP posterior mean of the trait given the response pattern. With EAP, `SE_F1` is the posterior SD conditional on the fitted item parameters and prior. It differs from the information-based curve and excludes item-calibration uncertainty. The prior shrinks weakly measured or extreme patterns, and different patterns with the same sum can yield different EAP scores. Check precision across the intended trait range and for patterns with few responses. Define a defensible missing-response rule and withhold scores for patterns with no observed responses. [mirt scoring reference](https://philchalmers.github.io/mirt/docs/reference/fscores.html).

For new respondents with the same form, preserve the fit and supply keyed responses in calibration item order through `response.pattern`. Verify coding, row IDs, and missingness before attaching scores. For any reported linear transformation, transform the uncertainty by the absolute multiplier. Document calibration, trait direction, scoring method and prior, and any limits on person-level use.

For an empirical score reliability summary, `fscores(fit, method = "EAP", returnER = TRUE)` provides the native calculation. With available scores and their SEs, `empirical_rxx()` provides the corresponding calculation for a specified score sample. Verify the variance definition used by `T_as_X`. For a model-based marginal coefficient over a stated trait density, use `marginal_rxx(fit, density = ...)` with a justified density. These coefficients summarize different targets and do not replace conditional precision or person-level uncertainty. [Empirical reliability](https://philchalmers.github.io/mirt/docs/reference/empirical_rxx.html), [marginal reliability](https://philchalmers.github.io/mirt/docs/reference/marginal_rxx.html).
