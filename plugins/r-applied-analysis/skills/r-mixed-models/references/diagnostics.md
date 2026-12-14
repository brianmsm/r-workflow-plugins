# Mixed-model diagnostics

Use these probes during verification. Choose the ones relevant to the fitted structure. Preserve material findings even when the code for inspecting a successful optimizer stays outside the analysis.

## Optimization, singularity and variance components

Review the fit's optimizer messages and warnings about the gradient or Hessian. If concern remains after checking coding, scale, support and rank, use `allFit()` and compare the log likelihoods, fixed effects and variance components in its `summary()`. Review warnings from each refit alongside the summary. Report changed optimizer settings and whether they affected the estimates. See [convergence](https://lme4.github.io/lme4/reference/convergence.html) and [optimizer comparisons](https://lme4.github.io/lme4/reference/allFit.html).

Check singularity separately with `isSingular()` and examine variances and correlations with `VarCorr()`. An optimizer can succeed at a boundary where the random-effects covariance has near-zero variance in at least one direction. For a multidimensional block, inspect the orthogonal components with `rePCA()` even when individual variances are positive. Investigate what the design can support and how the boundary affects inference before changing the random structure. See [singularity](https://lme4.github.io/lme4/reference/isSingular.html).

The examples use the package's optimizer defaults. Inspect the defaults for your installed version with `lmerControl()$optimizer` and `glmerControl()$optimizer`. See [fit controls](https://lme4.github.io/lme4/reference/lmerControl.html).

This exercise uses [Gaussian scores](example-inputs.md#gaussian-scores) and deliberately makes the observed person means identical to show a boundary estimate. The residual variation within people is retained.

```r
library(lme4)

boundary_scores <- scores |>
  dplyr::mutate(score = score - mean(score), .by = person)
boundary_fit <- lmer(score ~ week + (1 | person), data = boundary_scores)
VarCorr(boundary_fit)
isSingular(boundary_fit)
```

The expected boundary message and zero person variance establish singularity in this example. The fit retains the random intercept at the boundary.

## Gaussian residuals and cluster influence

Use `score_fit` from the [Gaussian example](gaussian-mixed-models.md#estimate-change-over-time-and-the-icc). Look for curvature or changing spread in conditional residuals versus fitted values and tail departures in the normal Q–Q plot. For longitudinal data, examine residuals against time within people and assess whether correlation persists with lag. Avoid treating the residuals as independent observations for a generic goodness-of-fit test.

```r
plot(
  fitted(score_fit),
  residuals(score_fit),
  xlab = "Fitted score",
  ylab = "Residual"
)
abline(h = 0, lty = 2)
qqnorm(residuals(score_fit))
qqline(residuals(score_fit))
```

Assess influence at the level supplying independent information. Here deleting one person at a time targets influence on the estimated week slope. Review these changes alongside the optimizer status recorded for each deletion. Investigate influential people and report sensitivity where the interpretation changes. See [lme4 influence diagnostics](https://lme4.github.io/lme4/reference/influence.merMod.html).

```r
person_influence <- influence(score_fit, groups = "person")
person_influence$converged
sort(abs(dfbetas(person_influence)[, "week"]), decreasing = TRUE)
```

## Binary outcome checks

Use `binary_fit` from the [binary example](binary-mixed-models.md#fit-a-person-specific-model). Inspect events and nonevents and cue variation within groups. Use response simulations with a statistic tied to the suspected lack of fit, and state whether simulations draw fresh random effects. Here all people have the same number of trials, so compare the observed spread of within-person event totals with a simulation envelope that includes new random intercept draws. For a design with unequal sizes or covariate distributions, choose a statistic that reflects that design. Check within-person patterns separately if serial dependence is plausible. This comparison checks one aspect of fit and the envelope is descriptive. See [simulate.merMod](https://lme4.github.io/lme4/reference/simulate.merMod.html).

```r
binary_rows <- model.frame(binary_fit)
simulated_trials <- simulate(binary_fit, nsim = 199, re.form = NA, seed = 41)
simulated_spread <- vapply(
  simulated_trials,
  function(y) sd(tapply(y, binary_rows$person, sum)),
  numeric(1)
)
sd(tapply(binary_rows$success, binary_rows$person, sum))
quantile(simulated_spread, c(0.025, 0.975))
```
