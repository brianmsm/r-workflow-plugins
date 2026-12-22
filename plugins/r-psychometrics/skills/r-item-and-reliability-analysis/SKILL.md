---
name: r-item-and-reliability-analysis
description: "Use when testing anchored binary differential item functioning (DIF), inspecting questionnaire or test items, implementing a declared scoring key, or estimating internal consistency and factor-model reliability in R. Use factor-analysis skills for dimensionality or model specification."
---

# Item and Reliability Analysis

For a research script, use `r-analytic-coding-principles` when available to decide which checks belong in the delivered code.

## Establish the Measurement Task

For anchored two-group binary DIF, start with [establishing a shared scale and testing candidate items](references/anchored-dif.md). Marginal group differences alone cannot establish DIF.

For item inspection or scoring, work within each intended score or subscale.

1. Identify the population, intended use and sampling unit. Compare response labels and counts with the declared categories before recoding. Resolve impossible values explicitly and distinguish omissions from structural skips.
2. Keep the raw responses. In a scored copy, reverse only the items named in the instrument key, using the declared endpoints even when the sample lacks an extreme category. Investigate unexpected correlations without changing the key to fit the sample.
3. Apply the instrument's missing-item rule. If unspecified, state the rationale for any proposed rule. Keep each item's valid response count, the number eligible for a score and the number with complete responses distinct. Inspect missingness, category counts and floor or ceiling concentrations before restricting rows. Interpret corrected item-rest associations within the intended score alongside item content and key direction.
4. Identify the rows contributing to each coefficient. Match eligibility when estimating consistency for the scored sample. With partial scores, pairwise covariances can still use different respondents. If an item is [constant on those rows](references/items-and-consistency.md#when-an-item-does-not-vary), resolve the item set before interpreting the coefficient.

## Choose the Reliability Target

### Classical internal consistency

For a justified alpha on the original sum, use `psych::alpha()` directly, even for a single estimate. Here `items_complete` contains only the keyed items for one score on its complete scoring rows. Verify that every item varies there and that the fitted item set and directions match the key.

```r
alpha_fit <- psych::alpha(items_complete)
alpha_fit$total$raw_alpha
alpha_fit$item.stats[, c("n", "r.drop")]
```

Standardized alpha targets a sum of standardized items. For a deletion question, examine alpha-if-deleted alongside item content and the item-rest association. Never drop items just to raise alpha.

Explain whether essential tau equivalence and uncorrelated errors are plausible for a reliability interpretation. Check a long scale with high alpha for redundancy. Neither a high value nor a cutoff establishes dimensionality, validity or fitness for use.

See [worked keying, eligibility, item diagnostics and bootstrap intervals](references/items-and-consistency.md) for implementation details. The example's complete-response rule applies only to that illustration.

### Factor-model reliability

If the structure is unknown, use `r-exploratory-factor-analysis`. For a specified model, use `r-cfa-sem` and read [how to assess the fit and choose the composite](references/model-based-reliability.md) before deciding whether the model supports the score.

- Review admissibility and relevant global and local fit in the inspection session. If evidence is pending or the model fails to support the score, defer the estimate and explain why at that step.
- For a supported sum, justify the score metric and variance denominator separately. An observed ordinal sum still leaves a choice between observed and model-implied variance.
- For a quick display by factor from a supported CFA `fit` with the default metric and denominator, show `semTools::compRelSEM(fit, simplify = -1)` directly where available. Adapt the call to the chosen target. Pass only options that change the estimate or returned structure.

## Keep the Analysis Inspectable

Keep keying, scoring and estimation separately editable. Show the calculation with the diagnostics that affect interpretation. Leave a display-only call unassigned. Save a fit for reuse, including interval extraction. Prefer native uncertainty output when it supplies the target interval.

Report the population and sample, items, scoring metric, missing-data handling, usable N per coefficient, estimate, uncertainty method, assumptions and limitations. A point estimate cannot establish individual precision. Account for measurement error in factor scores and prorated totals.

| Reader-facing output | Preserve |
| --- | --- |
| Keyed response distributions or conditional DIF curves with `r-research-visualization` | Valid-response denominators and missingness for frequencies, the common anchor scale for DIF |
| Reliability estimates with intervals across samples | Label score definitions and coefficient types. A change in the item set changes the score being compared. |
| Exact item summaries or coefficients with `r-statistical-tables` | Score metric, usable N, interval method and, where applicable, the observed or model-implied variance denominator |

## Related Measurement Tasks

- Use `r-irt` for basic IRT diagnostics and `r-measurement-invariance` for multigroup CFA. If the goal is to link forms or convert scores, use `r-irt-linking-equating`.
- Use the general-factor workflow in `r-cfa-sem` for continuous bifactor indices and higher-order score reliability. Exploratory hierarchical omega with `psych::omega()` requires its own justified structure and falls outside these recipes.
- Test-retest stability and rater agreement require separate methods. Neither alpha nor CFA composite reliability answers those questions.
