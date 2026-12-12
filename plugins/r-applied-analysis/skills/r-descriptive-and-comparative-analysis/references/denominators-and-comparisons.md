# Denominators and prespecified comparisons

Read for ordinary sample descriptions, mean contrasts and independent contingency tables. These recipes assume independent sampling units unless pairing is explicitly specified. Probability samples need the survey skill.

## Summaries and an independent mean contrast

Distinguish eligible N, observed N and missing N for each variable and group. A percentage among observed responses and a percentage among all eligible records answer different questions. Report the denominator beside the result; do not count a missing binary outcome as "no." Empty/all-missing groups have no estimable mean or proportion and must remain explicitly unestimable.

Declare the eligible groups as factor levels and retain those levels in the summary. This example includes group C with one eligible participant and no observed scores, and group D with no eligible participants. Both have unavailable statistics. The planned Welch contrast is **A minus B** among observed scores. Available-case summaries and a complete-case test do not correct selection bias from missingness.

```r
library(dplyr)
library(ggplot2)

comparison_data <- tibble::tibble(
  participant = 1:13,
  group = factor(
    c(rep(c("A", "B"), each = 6), "C"),
    levels = c("A", "B", "C", "D")
  ),
  score = c(8, 11, 9, 13, 10, NA, 10, 14, 12, 16, 15, NA, NA)
)

# Keep declared groups even when they have no eligible records.
score_summary <- comparison_data |>
  group_by(group, .drop = FALSE) |>
  summarise(
    n_eligible = n(),
    n_observed = sum(!is.na(score)),
    n_missing = sum(is.na(score)),
    mean = if (n_observed > 0) mean(score, na.rm = TRUE) else NA_real_,
    sd = sd(score, na.rm = TRUE),
    median = median(score, na.rm = TRUE),
    q1 = quantile(score, 0.25, na.rm = TRUE),
    q3 = quantile(score, 0.75, na.rm = TRUE),
    .groups = "drop"
  )
score_summary

observed_scores <- comparison_data |>
  filter(group %in% c("A", "B"), !is.na(score)) |>
  mutate(group = factor(group, levels = c("A", "B")))

broom::tidy(t.test(score ~ group, data = observed_scores))

ggplot(observed_scores, aes(group, score)) +
  geom_boxplot(width = 0.35, outlier.shape = NA) +
  geom_point(position = position_jitter(width = 0.07, height = 0, seed = 41)) +
  labs(x = "Group", y = "Observed score") +
  theme_minimal()
```

The default two-sample `t.test()` uses Welch inference and a 95% interval. Use a pooled-variance test only with a defensible common population variance. A preliminary variance test cannot establish that assumption. `broom::tidy()` shows the mean difference alongside the two group means and interval. The explicit factor order keeps the contrast A minus B. Examine skew, extremes, sample sizes and sampling before trusting a small-sample interval. An SD describes dispersion within a group. The test SE describes uncertainty in the mean difference.

If a standardized contrast is useful, specify the standardizer and small-sample correction before using `effectsize::hedges_g()` or a related method. With unequal variances, pooled SD, reference-group SD and other standardizers define different quantities. Keep the raw difference and do not silently substitute a standardized effect's interval for the Welch interval. No standardized-effect API is required by the example.

For a requested publication table, consider `gtsummary` and check its displayed grouping, missingness and denominator choices in the inspection session.

## Paired outcomes

Pair by verified participant identity, retain incomplete-pair counts and define the direction. The denominator is the number of complete pairs, not the number of separate measurements. Inspect the distribution of within-pair differences for skew and influential observations. These differences determine the uncertainty of the paired mean change.

```r
paired_data <- tibble::tibble(
  participant = 1:8,
  baseline = c(10, 12, 9, 14, 11, 13, NA, 16),
  followup = c(12, 13, 12, 15, 13, NA, 16, 18)
)
paired_data |>
  summarise(
    n_eligible = n(),
    n_complete_pairs = sum(!is.na(baseline) & !is.na(followup)),
    n_incomplete_pairs = n_eligible - n_complete_pairs
  )
complete_pairs <- paired_data |>
  tidyr::drop_na(baseline, followup)

t.test(complete_pairs$followup, complete_pairs$baseline, paired = TRUE)
```

When the paired approximation is in question, examine `change <- complete_pairs$followup - complete_pairs$baseline`. Show the individual differences for a small sample or use `qqnorm(change)` and `qqline(change)` to examine the tails. If one pair may drive the mean, compare the estimate with and without that pair as a labeled sensitivity check. Keep valid pairs in the primary analysis.

For more than two independent groups, `oneway.test(...)` supplies a Welch omnibus mean test by default. It does not supply the requested pairwise estimates. For prespecified adjusted contrasts use an explicit model and a compatible covariance/contrast method; do not mix a Welch omnibus test with unexamined homoskedastic pairwise inference. Repeated occasions require the dependence structure, not an independent one-way test.

## Independent categorical outcomes

Check the counts, unit of independence, expected cells and row/column orientation. For two independent binomial proportions, report their difference or another prespecified effect with its interval. Paired binary outcomes require a paired procedure.

```r
response_counts <- matrix(
  c(18, 32, 30, 20),
  nrow = 2,
  byrow = TRUE,
  dimnames = list(group = c("A", "B"), response = c("Yes", "No"))
)
prop.test(
  x = response_counts[, "Yes"],
  n = rowSums(response_counts),
  correct = FALSE
)
```

The proportion contrast is A minus B and the test and interval omit continuity correction here. For an omnibus question, use the Pearson test and check its expected cell counts during inspection. With this 2 × 2 table its uncorrected test repeats the uncorrected proportion test, without the difference interval.

```r
association_test <- chisq.test(response_counts, correct = FALSE)
association_test$expected
association_test
```

If the approximation is at issue, show the expected counts and explain the choice. A warning calls for reviewing how small the expectations are and how widespread sparsity is. In a larger table, one expectation below five does not by itself select Fisher's test. For exact or simulated inference, explain the conditioning on the margins. Identify Monte Carlo estimates and their simulation uncertainty.

For a sparse 2 × 2 table, Fisher inference reports a conditional odds ratio with its interval. The same orientation compares A's odds of a "Yes" with B's odds. The conditional estimate can differ from the sample cross-product ratio.

```r
fisher.test(response_counts)
```

The omnibus test addresses evidence of association. To describe its magnitude, show relevant proportions or a requested effect size. For [Cramér’s V](https://easystats.github.io/effectsize/reference/phi.html), identify the bias adjustment and interval sidedness in the actual output.

## Sources and checks

Native R documentation: [t.test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/t.test.html), [oneway.test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/oneway.test.html), [chisq.test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/chisq.test.html), [prop.test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prop.test.html), [fisher.test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html). See [effectsize standardizers](https://easystats.github.io/effectsize/reference/cohens_d.html) only when that quantity is requested. [R for Data Science: missing values](https://r4ds.hadley.nz/missing-values.html) distinguishes explicit and implicit missingness; it does not establish an inferential missing-data strategy.

The [validation runner](../../../tests/numerical-validation.R) checks denominators, contrast direction and intervals. See the [validation record](../../../docs/validation.md) for the scope of the reviewed cases.
