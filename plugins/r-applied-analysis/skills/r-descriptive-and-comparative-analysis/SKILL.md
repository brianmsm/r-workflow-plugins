---
name: r-descriptive-and-comparative-analysis
description: "Use for research descriptives, explicit missing-value denominators, prespecified group comparisons, or simple correlations in R. For probability-sample inference use r-survey-analysis; for covariate-adjusted models use r-regression-analysis."
---

# Descriptive and Comparative Analysis

## Establish the comparison

- Identify the observational unit, target population, outcome scale, group order and intended contrast. Distinguish independent groups, matched pairs and repeated/clustered observations before choosing a procedure.
- Separate eligible records, observed outcomes, complete pairs and the sample used by each test. Report missingness rather than silently treating missing responses as a category or a negative event.
- Decide whether the target is a mean difference, probability contrast, association or rank/distribution comparison. Choose from that question and the design, not from a Shapiro-Wilk or variance-test p-value switch.
- If weights describe a probability sample, carry the design into `r-survey-analysis`. A weighted descriptive mean alone supplies no design-based standard error.

## Estimate and inspect

Follow the requested or established preparation style (including base R or data.table). Default to tidyverse for tables. Use native `stats` calls for estimation. Keep each contrast's sample definition, fit and useful console output together. Use `r-analytic-coding-principles` for script style when available.

- For matched change, use [paired outcomes](references/denominators-and-comparisons.md#paired-outcomes). For distributions or independent groups, use [summaries and denominators](references/denominators-and-comparisons.md#summaries-and-an-independent-mean-contrast) or [contingency tables](references/denominators-and-comparisons.md#independent-categorical-outcomes).
- For Pearson/Spearman associations, rank tests or multiplicity, read [correlation-and-rank-methods.md](references/correlation-and-rank-methods.md).
- Prefer ggplot2 for editable displays. Show the native result or a supported package display that supplies the requested estimate, interval and denominators.
- Verify counts, group definitions, shape, influential observations, sparse cells and uncertainty during inspection. Retain exclusions and diagnostic evidence that justify or limit the comparison, such as the expected counts behind a chi-square approximation.

## Report and hand off

State the contrast direction, estimate, units, interval level/method, usable N, relevant missingness and any multiplicity adjustment. Distinguish a descriptive SD from an SE or confidence interval. A nonsignificant result does not demonstrate equivalence; an association does not establish causality.

For paired change, show linked complete pairs or their differences and identify incomplete records separately. For a correlation, inspect the scatter of the same pairs for curvature, ties and influential points. For a rank comparison, show distributions and avoid a median-shift claim without a defensible shift model. For proportions, name the denominator of each group. Pass these observations or verified contrasts and limits to `r-research-visualization` and exact summaries to `r-statistical-tables` when available.

Use regression for adjusted comparisons and interactions. More than two dependent occasions or substantive clustering needs a justified dependence model; consult `r-mixed-models` for clustered outcomes. For imputation and pooling see `r-missing-data`. Measurement/scoring validity belongs to the appropriate psychometric workflow.
