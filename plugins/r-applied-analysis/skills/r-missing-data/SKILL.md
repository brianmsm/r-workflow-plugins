---
name: r-missing-data
description: "Use to investigate missingness, choose a defensible incomplete-data strategy, or run single-level multiple imputation with mice in R. Covers imputation specification, diagnostics, sensitivity analysis and pooling scalar estimates from ordinary linear and binary regression."
---

# Missing-Data Analysis

1. Define the estimand, unit and eligible sample before counting missing values. Use the data-wrangling capability for special codes and retain the distinction between unobserved, ineligible and structurally undefined values.
2. Count missingness by analysis variable and pattern, then examine recorded reasons, timing and associations with observed data. State the assumptions for the target inference. Observed-data diagnostics cannot establish MAR.
3. Choose an assumption and method together. A complete-case analysis needs an estimand-specific selection argument. Multiple imputation (MI) needs a plausible imputation model, and observed-data likelihood needs a supported model for the observed records. Plan sensitivity analyses for departures that could change the conclusion.
4. For MI, show targets and predictors. Encode categories by meaning even when stored as numbers. An incomplete auxiliary left unimputed can block other imputations. Impute it appropriately or exclude it from the affected equations.
5. Fit the substantive model in each completed set. Verify donor support, convergence, actual rows, terms and contrasts against the intended analysis. Resolve unexpected exclusions before pooling the same scalar estimate and its variance across fits. Check pooling in the verification session. Include the diagnostics needed to assess the actual assumptions or problems. Show selected plots directly and keep routine event logs outside an interactive script. Use `r-analytic-coding-principles` for script style when available.

## Read for the current decision

- [Strategy and sensitivity](references/strategy-and-sensitivity.md) for missingness assumptions, complete-case or likelihood decisions, and an MNAR sensitivity example.
- [Imputation specification](references/imputation-specification.md) for an explicit `mice()` setup with synthetic data, compatibility, diagnostics and protection of structural missing values.
- For completed `lm()` or `glm()` fits, use [ordinary regression pooling](references/pooling-and-reporting.md#ordinary-regressions). Check the [complete-data degrees of freedom and link-scale uncertainty](references/pooling-and-reporting.md#variance-and-degrees-of-freedom).

For communication, compare the pooled estimate and interval across named sensitivity scenarios in `r-research-visualization` or show exact estimates, sample sizes and assumptions with `r-statistical-tables` if available. State which assumptions change the substantive conclusion. Retain the pooled limits for each scenario. The spread across scenarios measures sensitivity to assumptions. Keep chain traces for assessing the imputation process.

Route technical likelihood settings to the capability that owns the model. Survey, multilevel and latent-variable MI, ordinal SEM, joint tests, pooled fit statistics and nonlinear averages require separately supported procedures.
