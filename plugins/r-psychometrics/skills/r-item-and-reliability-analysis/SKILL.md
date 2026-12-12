---
name: r-item-and-reliability-analysis
description: "Use when inspecting questionnaire or test items, implementing a declared scoring key, or estimating internal consistency and factor-model reliability in R. Use factor-analysis skills for dimensionality or model specification."
---

# Item and Reliability Analysis

Establish what score is being interpreted, for which population and use. Reliability concerns that score under stated assumptions; it is not evidence by itself that a scale is unidimensional or valid.

## Establish the Measurement Task

- Identify the item response scale, valid categories, key direction, intended subscales, sampling unit and missing-item rule. Check labels and observed frequencies against the declared valid categories before recoding. Resolve impossible responses explicitly, and inspect constant items on the rows used for each coefficient.
- Preserve raw items. Reverse only items identified by the instrument's key, using the declared scale endpoints. Do not reverse from sample correlations or delete items to maximize a coefficient.
- Inspect category counts, missingness, floor/ceiling patterns and corrected item-rest associations within the intended score. Keep available-item and complete-score denominators explicit.
- For scoring and classical internal consistency, read [items-and-consistency.md](references/items-and-consistency.md). Its synthetic example includes a declared reverse key and an explicit complete-score rule; those are example decisions, not defaults for every instrument.

## Choose the Reliability Target

- Use `psych::alpha()` for a justified classical coefficient. Distinguish raw alpha for an original-metric sum from standardized alpha. After applying the declared key, use the installed version's verified no-reversal setting. Use `delete = FALSE` to keep the specified item set. Inspect constant items on the analysis rows, and interpret item-rest correlations and alpha-if-deleted in light of item content.
- Explain the assumptions connecting alpha to score reliability, including essential tau equivalence and uncorrelated errors. A large alpha can reflect redundancy or test length. A universal reliability cutoff cannot decide adequacy for an intended use.
- For CFA-based reliability, read [model-based-reliability.md](references/model-based-reliability.md) before deciding whether the model supports the score. Justify the score metric and variance denominator separately. Pass only options that change the required estimate or returned structure.
- Do not treat exploratory `psych::omega()`, CFA-based composite reliability, alpha, temporal stability and rater agreement as interchangeable. Exploratory hierarchical omega requires a justified structure and is outside this initial recipe.
- If the measurement model is unknown, combine with `r-exploratory-factor-analysis`; if specified, use `r-cfa-sem` before interpreting model-based reliability. Do not turn an unreliable or inadmissible model into a polished coefficient table.

## Keep the Analysis Inspectable

Keep keying, score construction and coefficients editable. Retain diagnostics that interpret a score or coefficient. Resolve fit-dependent decisions in the inspection session and show the justified calculation directly. Explain any unavailable coefficient at that step.

For a quick view of coefficients by factor, show `semTools::compRelSEM(fit, simplify = -1)` directly when supported. Keep the chosen scale and denominator. When the only next line would print the result, leave the call unassigned. Keep an object for actual reuse, such as extracting intervals from an alpha fit. Use the procedure's own uncertainty output when it supplies the target interval.

Report the population/sample, item set, score metric, missing-data handling, usable N, coefficient and uncertainty method, model assumptions and relevant limitations. A point estimate alone does not describe score precision for each individual. Do not present a factor score or prorated total as error-free.

## Boundaries

This skill supports item diagnostics, declared scoring, classical alpha and conventional single-group CFA-based reliability. General import/joins belong to data preparation; general imputation, survey variance, test-retest and rater-agreement procedures need their own supported method. Invariance and basic IRT are a later delivery; DIF, bifactor/S-1, linking and advanced score methods are deferred. An out-of-scope request can still be handled with appropriate expertise, but must not be described as validated by this skill.
