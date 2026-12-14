# Model fitting and metric

Use the keyed respondent-by-item matrix or data frame. For these complete synthetic examples all declared categories occur. On supplied data, inspect per-item counts with `lapply(as.data.frame(items), table, useNA = "always")` and record the actual estimation sample using `extract.mirt(fit, "rowID")` after fitting. `mirt()` can calibrate from partially observed patterns under an ignorable missingness assumption. Consider the response and missingness processes when choosing an analysis sample. Document any informative omissions, structural skips, or patterns with no observed responses. [mirt fitting reference](https://philchalmers.github.io/mirt/docs/reference/mirt.html), [mirt extraction reference](https://philchalmers.github.io/mirt/docs/reference/extract.mirt.html), [Chalmers (2012)](https://www.jstatsoft.org/article/view/v048i06).

## Binary responses

Use `binary_items` or run the [binary preparation](example-data.md#binary-responses). A 2PL allows item-specific discrimination. The Rasch model imposes equal discrimination, appropriate when that constraint is part of the measurement design or is scientifically defensible. Consider a lower-asymptote model such as 3PL only when the response mechanism and calibration evidence support estimating it. [mirt model families](https://philchalmers.github.io/mirt/docs/reference/mirt.html).

```r
library(mirt)

fit_2pl <- mirt(binary_items, 1, itemtype = "2PL")
fit_2pl
coef(fit_2pl, IRTpars = TRUE, simplify = TRUE)
```

On the default 2PL metric the latent mean is 0 and variance is 1. With the logistic scaling constant equal to 1, `P(Y = 1 | theta) = plogis(a * theta + d)` and the traditional difficulty is `b = -d / a`. At `theta = b` the probability is 0.5. Check the direction of all slopes against the keying and factor orientation, and investigate near-zero slopes before interpreting their difficulty estimates. [Coefficient reference](https://philchalmers.github.io/mirt/docs/reference/coef-method.html).

Use the fitted object's `coef()` method for either metric. For a table with one row per item in a homogeneous model, use the `$items` matrix from `coef(fit, IRTpars = TRUE, simplify = TRUE)` where the conversion applies. For one row per parameter with native interval endpoints, use `coef(fit, IRTpars = TRUE, as.data.frame = TRUE, CI = .95)` on a fit with a usable covariance matrix from `SE = TRUE`. In mirt 1.48 this returned a matrix with parameter names in its row names and included group-parameter rows. Check the returned class and preserve those names when preparing the table. The default `printSE = FALSE` requests intervals, with delta-method uncertainty where applicable. Keep fixed parameters and their unavailable interval endpoints distinguishable from estimates. [Coefficient reference](https://philchalmers.github.io/mirt/docs/reference/coef-method.html).

If equal slopes are a candidate, fit the restriction on the same respondents and items. `itemtype = "Rasch"` fixes slopes at 1 and frees the latent variance, with the mean fixed at 0. Its item locations and person scores use that calibration's units. Use a common metric before comparing raw coefficients or scores across parameterizations. [mirt Rasch specification](https://philchalmers.github.io/mirt/docs/reference/mirt.html).

```r
fit_rasch <- mirt(binary_items, 1, itemtype = "Rasch")
fit_rasch
coef(fit_rasch, IRTpars = TRUE, simplify = TRUE)
```

The example was generated with varying slopes. Compare the AIC values in the fit displays when both models use the same responses and comparable likelihoods. Inspect fit and residuals under the restriction. Use [binary diagnostics](diagnostics-and-scoring.md#binary-fit).

## Ordered responses

Use `ordered_items` or run the [ordered preparation](example-data.md#ordered-responses). The graded response model (GRM) describes cumulative endorsement. With positive discrimination, `b_k` is the trait location where the probability of responding in category `k` or higher is 0.5. The category traces are probabilities for individual categories. Use `probtrace(extract.item(fit_grm, 1), theta)` when the values are needed, with `theta` a grid in the fitted trait units. The default latent metric fixes mean 0 and variance 1. [Samejima (1969)](https://doi.org/10.1007/BF03372160), [mirt model families](https://philchalmers.github.io/mirt/docs/reference/mirt.html), [category probabilities](https://philchalmers.github.io/mirt/docs/reference/probtrace.html).

```r
library(mirt)

fit_grm <- mirt(ordered_items, 1, itemtype = "graded")
fit_grm
coef(fit_grm, IRTpars = TRUE, simplify = TRUE)
itemplot(fit_grm, 1, type = "trace")
```

Use a generalized partial credit model (GPCM) when adjacent-category transitions match the scoring process, such as ordered levels of partial credit with item-specific discrimination. In `gpcmIRT`, the step at which adjacent categories are equally likely has a different interpretation from a GRM cumulative threshold. Step estimates can be out of order. Inspect frequencies, category traces, content, and stability before revising scoring. Use `itemtype = "Rasch"` with ordered partial-credit items when a common slope is required, with the same fixed-slope identification as in the binary example. [Muraki (1992)](https://doi.org/10.1177/014662169201600206), [mirt GPCM and partial credit specifications](https://philchalmers.github.io/mirt/docs/reference/mirt.html).

```r
fit_gpcm <- mirt(ordered_items, 1, itemtype = "gpcmIRT")
fit_gpcm
coef(fit_gpcm, simplify = TRUE)
itemplot(fit_gpcm, 1, type = "trace")
```

The GPCM illustrates adjacent-category interpretation on the same GRM-generated data. For a real comparison, compare information criteria and diagnostics and justify the category mechanism. A conventional nested likelihood-ratio test between GRM and GPCM is inappropriate. Use [ordered diagnostics](diagnostics-and-scoring.md#ordered-fit).

For item-parameter inference, refit on the intended sample with `SE = TRUE`, inspect parameter covariance quality, and verify any transformed intervals on the reported metric. Investigate convergence warnings, extreme or unstable estimates, sparse categories, and sensitivity to quadrature when they affect the decision. Report the actual identification and parameterization. [mirt estimation reference](https://philchalmers.github.io/mirt/docs/reference/mirt.html), [coefficient reference](https://philchalmers.github.io/mirt/docs/reference/coef-method.html).
