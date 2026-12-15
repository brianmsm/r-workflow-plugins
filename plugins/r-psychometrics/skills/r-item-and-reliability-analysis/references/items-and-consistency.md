# Items, Declared Scoring and Internal Consistency

## Decisions that change the score

The example resamples independent respondents. For clustered samples, repeated measures or rater agreement, reconsider the unit of analysis and uncertainty method.

Distinguish omissions from structural skips. Use the instrument's missing-item rule or a stated analysis rationale. Neither `rowMeans(..., na.rm = TRUE)` nor the defaults of `alpha()` establish eligibility. Apply the same eligibility rule to the coefficient when the target is the scored sample.

For the original sum, extract `raw_alpha`. A coefficient based on standardized items targets another score. If the reliability assumptions fail, avoid interpreting alpha as a guaranteed lower bound.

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
alpha_fit <- psych::alpha(items_complete, n.iter = 200)
options(previous)

alpha_fit$total$raw_alpha
alpha_fit$item.stats[, c("n", "mean", "sd", "r.drop")]
alpha_fit$boot.ci
```

The 200 bootstrap resamples keep the example runnable. In psych 2.6.9 on Linux, parallel resampling can vary across runs with the same seed. The example restores the previous option after resampling. Omit this setup for a point estimate. Choose the resample count for the precision needed and report the unit, method and usable resamples. The native `boot.ci` contains the percentile summary of raw alpha. Use its endpoints for the 95% interval and inspect `boot` for usable draws. Analytical intervals printed by `alpha()` use different calculations.

All-missing respondents remain missing scores. Counts are reported before complete-case selection, so item and score denominators can be reconstructed. Complete-case analysis can be biased under realistic missingness; do not present this convenient synthetic choice as a solution to missing-data inference. Pairwise covariance estimates may use different respondents and need not form a positive-definite matrix.

In psych 2.6.9 the ordinary call keeps the supplied directions without further arguments. Investigate unexpected negative associations against the manual. Alpha computed from polychoric correlations concerns underlying responses, while alpha for the numeric category scores concerns that observed scoring rule.

## When an item does not vary

Check the coding, skips and selection of scoring rows. A concentration at one response with some variation is different from zero variance. Report the restriction and its implications for this sample. Keep the declared items unless a change is justified.

With a constant item, `alpha()` warns and by default drops it from the coefficient but still counts it in the returned scores. Identify the item. If the reduced set is appropriate, name that set and compute its score and coefficient consistently. Otherwise defer the affected estimate and report the other scales. Never label the reduced coefficient as the original scale's alpha.

Setting `delete = FALSE` prevents automatic removal but cannot make a correlation with a constant item defined. In psych 2.6.9 the call can fail. The covariance formula for raw alpha can still yield a number when the sum varies. Retaining a constant changes the item count in that formula without adding variation. This alone does not justify a reliability interpretation. With zero variance of the sum, raw alpha is undefined.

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
