# Items, Declared Scoring and Internal Consistency

Use for observed item distributions, a known scoring key and a classical internal-consistency coefficient. The unit here is an independently sampled respondent. Clustered samples, repeated measures and rater agreement require an appropriate dependence/uncertainty method.

## Decisions that change the score

Confirm the instrument's valid endpoints and reverse key before looking at correlations. Preserve the original responses, and distinguish omitted responses from structural not-applicable values. Missing-item rules must come from the instrument or a stated analysis rationale; neither `rowMeans(..., na.rm = TRUE)` nor alpha's defaults establish a defensible rule.

Raw alpha describes a unit-weighted sum on the original metric; standardized alpha describes standardized items. For covariance matrix S and k items, raw alpha is k/(k - 1) times [1 - trace(S)/sum(S)]. Its interpretation as reliability needs assumptions such as essential tau equivalence and uncorrelated errors. Under violations it need not be a dependable lower bound. Alpha alone cannot establish dimensionality, content coverage or validity.

Item-rest correlations use the other items, avoiding item-total overlap. Inspect them together with item wording, response distributions and the intended subscale. Alpha-if-deleted does not decide whether an item should be removed.

## Key the items and estimate alpha

Use `items_raw` with one respondent per row and only the six item columns (`q1`–`q6`). The response categories are 1 to 5; q3 and q6 have a declared reverse key. The example requires all six responses for a score and estimates alpha on the same complete cases. This is a transparent illustration, not a recommended missing-item rule for other instruments. For a standalone run, use the [raw responses with missing items](example-data.md#raw-item-responses).

```r
library(dplyr)
library(tidyr)

# Apply the documented key; retain items_raw ----
items_scored <- items_raw |>
  mutate(q3 = 6L - q3, q6 = 6L - q6)
item_names <- names(items_scored)

item_counts <- items_scored |>
  pivot_longer(everything(), names_to = "item", values_to = "response") |>
  count(item, response) |>
  complete(item, response = 1:5, fill = list(n = 0L)) |>
  mutate(
    n_total = sum(n),
    n_valid = sum(n[!is.na(response)]),
    proportion_all = n / n_total,
    proportion_valid = if_else(is.na(response), NA_real_, n / n_valid),
    .by = item
  )
item_counts

# Complete-score rule and its denominator ----
scores <- items_scored |>
  mutate(
    n_answered = rowSums(!is.na(pick(all_of(item_names)))),
    # Missing responses propagate, so only complete sets receive a sum.
    total = rowSums(pick(all_of(item_names)))
  )
score_counts <- scores |>
  summarise(n_respondents = n(), n_scored = sum(!is.na(total)))
score_counts

items_complete <- items_scored |>
  drop_na()

# Alpha for the original metric, not a dimensionality test ----
# Use one process for repeatable bootstrap draws with psych.
previous <- options(mc.cores = 1)
set.seed(20302)
alpha_fit <- psych::alpha(items_complete, delete = FALSE, n.iter = 200)
options(previous)

alpha_fit$total$raw_alpha
alpha_fit$item.stats[, c("n", "mean", "sd", "r.drop")]
alpha_fit$boot.ci
```

The 200 bootstrap resamples keep the example runnable. In psych 2.6.9 on Linux, parallel resampling can vary across runs with the same seed. The example restores the previous option after resampling. Omit this setup for a point estimate. Choose the resample count for the precision needed and report the unit, method and usable resamples. The native `boot.ci` contains the percentile summary of raw alpha. Use its endpoints for the 95% interval and inspect `boot` for usable draws. Analytical intervals printed by `alpha()` use different calculations.

All-missing respondents remain missing scores. Counts are reported before complete-case selection, so item and score denominators can be reconstructed. Complete-case analysis can be biased under realistic missingness; do not present this convenient synthetic choice as a solution to missing-data inference. Pairwise covariance estimates may use different respondents and need not form a positive-definite matrix.

Investigate constant items and impossible values before estimating alpha. In the checked version, `check.keys` defaults to `FALSE`, so the analysis keeps the key already applied. The model input is already complete, so its covariance uses the same rows under the default calculation. `delete = FALSE` preserves the item set. Use `alpha.drop` separately when item deletion is a specific diagnostic question. Alpha computed from polychoric correlations concerns underlying responses, while alpha for the numeric category scores concerns that observed scoring rule.

## Follow up an item or interval concern

- For standardized items, `alpha_fit$total$std.alpha` uses the correlation matrix. Label that target separately from the coefficient for the raw sum.
- For sensitivity to a particular item, inspect `alpha_fit$alpha.drop` together with its content, key and item–rest association. A larger coefficient after deletion cannot establish that the revised score measures the intended construct.
- For a bootstrap interval, check `sum(is.finite(alpha_fit$boot[, "raw_alpha"]))` against the requested number of draws. Investigate unavailable draws and report the usable denominator. The displayed `boot.ci` concerns raw alpha.

## Sources and checked API

- [psych alpha documentation](https://personality-project.org/r/psych/help/alpha.html): key checking, raw/standardized coefficients, item-rest correlations and bootstrap output.
- [McNeish (2018), Thanks coefficient alpha, we'll take it from here](https://doi.org/10.1037/met0000144): reliability assumptions and alternatives.
- [Raykov and Marcoulides (2019), Thanks coefficient alpha, we still need you!](https://pmc.ncbi.nlm.nih.gov/articles/PMC6318747/): conditions under which alpha remains useful.
- [semTools composite reliability](https://rdrr.io/cran/semTools/man/compRelSEM.html): a distinct model-based path, developed in the companion reference.

Executable API checked with psych 2.6.9, dplyr 1.2.1 and tidyr 1.3.2. Numerical evidence and its limits are in the plugin's [validation record](https://github.com/brianmsm/r-workflow-plugins/blob/r-psychometrics-v0.1.0/plugins/r-psychometrics/docs/validation.md).
