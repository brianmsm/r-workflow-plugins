---
name: r-survey-analysis
description: "Use to estimate population summaries, domain contrasts or regressions from probability samples in R with sampling weights, strata, clusters or replicate weights. Preserve design-based uncertainty with survey; ordinary weighted regression is insufficient."
---

# Survey Analysis

Use `survey` as the inferential reference. Preserve the design from sample declaration through the reported estimate and uncertainty.

## Recover the design

Establish the target population and observational unit; sampling stages; PSU/cluster IDs; strata; final analysis weight; finite-population information if relevant; and any provider-supplied replicate-weight specification. Distinguish inverse-probability/calibrated weights from frequency, precision or arbitrary importance weights.

Use available documentation and existing design objects. If crucial design metadata are unavailable, describe what can be estimated and what uncertainty remains unidentified; do not invent `ids = ~1`, strata, replicate scales or a lonely-PSU remedy. Do not automatically install packages or change the project environment.

## Declare and analyze

- For a subpopulation, [preserve the parent design](references/design-and-domains.md#domains-preserve-the-parent-design). See the same guide for design construction, missing denominators, means, proportions, totals or [replicates](references/design-and-domains.md#a-bounded-replicate-example).
- Read [regression-and-reporting.md](references/regression-and-reporting.md) for design-based regression, contrasts, degrees of freedom and output verification.
- Define the design on the full sampled records covered by the sampling documentation, with valid design metadata; express analytic eligibility and domains using `subset(design, ...)`. Filtering records before rebuilding a design can change its variance calculation.
- Use `svymean()`, `svytotal()`, `svyciprop()`, `svyby()` and `svyglm()` as appropriate. State the Taylor/replicate variance method, df and interval procedure. A weight sum is not an effective sample size.
- Inspect PSUs per stratum, valid design variables, missing outcomes and domain support. A lonely-PSU policy is a substantive variance choice, not a warning-suppression switch.

Keep the design or domain choice beside each estimate and its useful output. Follow the requested or established preparation style (including base R or data.table). Default to tidyverse for tables and ggplot2 for displaying design-based estimates. Show the native `survey` result or a class-appropriate formatted output that preserves the variance method, degrees of freedom and confidence intervals. Check agreement in the inspection session. Use `r-analytic-coding-principles` for script style when available.

## Report and hand off

Separate unweighted records, weighted population estimates, observed-outcome denominators and model sample size. Report weight meaning, stages/strata/clusters, domain definition, variance/df/CI method and missing-data treatment.

Plot domain estimates with design-based intervals and label their unweighted counts. For a difference, use its own design-based interval accounting for covariance between domain estimates. Pass the verified estimates and limits to `r-research-visualization` or `r-statistical-tables` when available.

Do not replace design inference with `lm(weights = ...)`, ordinary chi-square/t-tests, generic iid diagnostics or an unverified prediction wrapper. Sampling inference does not remove nonresponse, measurement error, confounding or ecological-interpretation problems.

This slice covers Taylor designs and a checked stratified jackknife example. Provider-specific replicate schemes need their documented settings. Weight construction/calibration, PPS without-replacement special cases and combinations with imputation, multilevel or latent models require additional joint validation.
