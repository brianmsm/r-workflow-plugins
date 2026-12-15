---
name: r-mixed-models
description: "Use for Gaussian linear mixed models and binary logistic random-intercept models in R for repeated or clustered observations, including a null-model ICC. Specify dependence, check convergence and singularity, and distinguish cluster-specific from integrated predictions. Route probability-sample inference to r-survey-analysis."
---

# Mixed Models

For a research script, use `r-analytic-coding-principles` when available to decide which checks belong in the delivered code.

## Specify the question and dependence

Start with the outcome, target contrast or prediction and units at each level. If probability sampling governs inference, use `r-survey-analysis` for weights, PSUs and strata. A random intercept cannot replace the design. Both `lmer()` and `glmer()` treat `weights` as prior weights.

1. Map grouping keys and timing to the design, including nested or crossed units. Identify the intended rows for each fit. Check cluster counts, sizes and within-cluster predictor ranges on those rows.
2. Choose a meaningful zero for time or other continuous predictors. To separate within- and between-cluster associations, define which observations enter each cluster mean. Include both the mean and each observation's deviation from it. Grand-mean centering alone still combines the associations. See [Enders and Tofighi](https://www.stat.cmu.edu/~brian/valerie/617-2022/week10/Enders%20Tofighi%20-%20centering%20-%202007.pdf).
3. Use a random intercept for varying baselines. For a varying within-cluster effect, count how many groups supply observations across the predictor range before adding a random slope. With repeated measurements, check for residual dependence by time lag even after fitting a shared intercept.

## Fit and interpret

Keep each model's sample, editable formula, fitting call and requested output together. Prefer native or class-supported output that identifies the interval or test method.

### Gaussian variance before adjustment

For the share of variance between groups before accounting for predictors, fit a null model on the intended sample. Here the groups are people, with one [continuous score per visit](references/example-inputs.md#gaussian-scores).

```r
null_fit <- lme4::lmer(score ~ 1 + (1 | person), data = scores)
performance::icc(null_fit)
```

Prefer this extraction to manual reconstruction. With one random intercept and independent errors of equal variance, the ICC denominator is the sum of between-person and residual variances. Neither ICC column from a model with predictors recovers the null fit.

### Other targets

| Target | Decision before fitting or predicting |
| --- | --- |
| [Gaussian covariates, random slopes, intervals or model comparisons](references/gaussian-mixed-models.md) | For a likelihood-ratio comparison of nested fixed effects, fit both models by ML on identical rows with the same random effects. Testing zero random-effect variance needs a boundary-aware procedure. |
| [Binary logit fit, conditional odds ratios or probabilities](references/binary-mixed-models.md) | Interpret the odds ratio at a fixed cluster effect. For probabilities, distinguish a known cluster's fitted effect, a zero effect (`re.form = NA` in `predict()`) and averaging probabilities over the fitted distribution of new cluster effects. |

### Check the fit before interpreting it

Compare observed and fitted rows, cluster counts and sizes. Revisit predictor support if exclusions changed the design. Use public methods throughout. Never access private slots.

- Inspect optimizer warnings and `summary(fit)`. Check `lme4::isSingular(fit)` and `lme4::VarCorr(fit)` separately. A converged fit can be singular. Investigate [optimization or boundary findings](references/diagnostics.md#optimization-singularity-and-variance-components) before changing the random structure.
- Assess residual structure and influential clusters separately. For [Gaussian residuals and cluster influence](references/diagnostics.md#gaussian-residuals-and-cluster-influence), inspect patterns within groups and the effect of deleting whole clusters. For [binary outcome checks](references/diagnostics.md#binary-outcome-checks), review sparse events, separation and simulated responses against the observed design.

Keep routine checks and refits in verification. Include a diagnostic in the analysis script when requested or when it explains a material finding or decision.

### Report the result

- Give the fitted sample and group counts, fixed and random structures, likelihood, applicable link, changed optimizer settings, convergence and boundary findings. Identify the effect scale and interval or test method.
- For new clusters, state which effects were fixed or which distribution was averaged over. Distinguish uncertainty in the fitted mean from variation in a future observation.
- Define the reported ICC and any marginal or conditional R² on the model's scale. An index alone establishes neither adequacy nor causality.

For trajectories, show the model mean over supported times with its interval. Label any overlaid cluster curves as conditional and keep them within each cluster’s observed range. In binary models, identify whether the displayed probabilities integrate over new cluster effects.

For tables, pass verified fixed effects and variance components to `r-statistical-tables`. For editable figures, pass predictions and intervals for the chosen target to `r-research-visualization`.
