# Gaussian mixed models

## Estimate change over time and the ICC

Use `scores` with a continuous `score`, elapsed `week` and a grouping key `person`. For reproduction, run [Gaussian scores](example-inputs.md#gaussian-scores). The fixture has 36 people with five visits each. Week zero is baseline. Every person has the same visit schedule, so week has no between-person variation in its mean. The model estimates a common weekly change and a person-specific deviation at baseline. For a varying slope supported by the design, `(1 + week | person)` also estimates the slope variance and its covariance with the intercept. See the [lme4 model paper](https://www.jstatsoft.org/article/view/v067i01).

```r
library(lme4)

score_fit <- lmer(score ~ week + (1 | person), data = scores)
summary(score_fit)
confint(score_fit, parm = "week", method = "profile")
```

The week coefficient is the expected score change per week under the model. The summary uses the REML fit. The interval for the fixed slope profiles the ML likelihood because `lme4` refits internally for profiling. A fixed-effect Wald interval uses a local normal approximation and the estimated SE. If a Gaussian fixed-effect test needs a denominator df, choose and report a supported approximation such as Satterthwaite or Kenward–Roger with `lmerTest`. The native `lmer()` coefficient table supplies a t statistic without a denominator df or p-value. See [lme4 intervals](https://lme4.github.io/lme4/reference/confint.merMod.html), the [profiling implementation](https://github.com/lme4/lme4/blob/master/R/profile.R) and the [lmerTest paper](https://www.jstatsoft.org/article/view/v082i13).

This fit includes week. For the share of variance between people before accounting for week, use the [null model](../SKILL.md#fit-and-interpret).

Here the adjusted ICC is the correlation between two scores from the same person conditional on the fixed predictors. With one random intercept and independent homoskedastic errors, its denominator is the sum of person and residual variances. The unadjusted ICC also includes fixed-effect variance in its denominator.

```r
performance::icc(score_fit)
```

With random slopes, the correlation between two observations depends on both predictor values. A single variance-based ICC summarizes the fitted design. If requested, `performance::r2_nakagawa()` returns marginal R² for fixed effects and conditional R² for fixed and random effects together. Report the model and definition used, including the scale and observation-level variance convention if adapting to a GLMM. See [performance ICC](https://easystats.github.io/performance/reference/icc.html) and [Nakagawa, Johnson and Schielzeth](https://doi.org/10.1098/rsif.2017.0213).

## Compare nested fixed effects using ML

To test the addition of week, fit both models by ML on the identical rows with the same random effects. Define the common sample using the union of variables in the two models, including any weights or offsets. Here there are no missing records. Verify that both fitted model frames contain the same observations in the same order.

```r
comparison_scores <- scores |>
  tidyr::drop_na(score, week, person)

score_null_ml <- lmer(
  score ~ 1 + (1 | person),
  data = comparison_scores,
  REML = FALSE
)
score_week_ml <- lmer(
  score ~ week + (1 | person),
  data = comparison_scores,
  REML = FALSE
)
anova(score_null_ml, score_week_ml)
```

This likelihood-ratio test uses an asymptotic chi-square reference with one df, the number of added fixed coefficients. For small or weakly identified designs, assess whether the asymptotic reference is adequate for the question. REML likelihoods depend on the fixed-effect specification. `anova()` normally refits REML models with ML for this comparison. Testing a zero random-effect variance is a boundary problem and needs its own calibrated test, such as a parametric bootstrap under the null or a restricted likelihood-ratio procedure under applicable model assumptions. See [merMod comparisons](https://lme4.github.io/lme4/reference/merMod-class.html) and [Crainiceanu and Ruppert](https://onlinelibrary.wiley.com/doi/10.1111/j.1467-9868.2004.00438.x/full).
