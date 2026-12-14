# Binary logistic mixed models

## Fit a person-specific model

Use `trials` with one 0/1 `success` per trial, an indicator `cue` (0 absent, 1 present) and grouping key `person`. For reproduction, run [binary responses](example-inputs.md#binary-responses). Each of the 80 people has trials in both cue conditions and the model lets their baseline log odds vary. The coefficient compares cue conditions at the same person effect. Changing this design can change the interpretation.

```r
library(lme4)

binary_fit <- glmer(
  success ~ cue + (1 | person),
  data = trials,
  family = binomial(),
  nAGQ = 9
)
parameters::model_parameters(
  binary_fit,
  effects = "fixed",
  exponentiate = TRUE,
  ci_method = "wald"
)
```

The cue row reports the conditional odds ratio and the back-transformed log-odds Wald interval. The example uses nine adaptive Gauss–Hermite quadrature points to approximate the likelihood for one scalar random intercept. The default `nAGQ = 1` uses Laplace. Record the approximation and use compatible settings in any fit comparison. See [glmer documentation](https://lme4.github.io/lme4/reference/glmer.html) and [parameters extraction](https://easystats.github.io/parameters/reference/model_parameters.html). Check sparse outcomes, separation and model fit before interpreting the interval.

## Predict at a fixed cue setting

For trials with the cue present, compare the fitted probability for an observed person, the fitted probability at a person effect of zero and the average probability for a person drawn from the fitted population. Keep cue fixed at 1 for all three targets.

```r
observed_person <- tibble::tibble(cue = 1, person = trials$person[1])
new_person <- tibble::tibble(cue = 1, person = "new_person")

known_probability <- predict(binary_fit, observed_person, type = "response")
zero_log_odds <- predict(binary_fit, new_person, re.form = NA, type = "link")
person_sd <- sqrt(
  insight::get_variance(binary_fit, component = "intercept")$var.intercept
)
integrated_probability <- integrate(
  function(z) plogis(zero_log_odds + person_sd * z) * dnorm(z),
  lower = -Inf,
  upper = Inf
)$value

tibble::tibble(
  observed_person = known_probability,
  zero_random_effect = plogis(zero_log_odds),
  new_person_average = integrated_probability
)
```

With the default `re.form = NULL`, a known person's fitted effect enters the prediction. For this one-grouping-factor model, `allow.new.levels = TRUE` with `re.form = NULL` gives a new person a zero effect. `re.form = NA` gives the zero-effect target for any person. The integrated target averages inverse-logit probabilities over the fitted normal distribution of new person effects. It conditions on cue and does not average over other covariates or over the fitted effects of observed people. The inverse logit of the average log odds generally differs from the average probability. See [predict.merMod](https://lme4.github.io/lme4/reference/predict.merMod.html) and [Hedeker et al.](https://academic.oup.com/biometrics/article-abstract/74/1/354/7521355).

These are plug-in estimates. For uncertainty in the integrated mean, a model-based parametric bootstrap can refit the model and recompute the integral using each refit's coefficients and random-effect SD. For prediction of a new person's probability, include the draw of their random intercept. For prediction of a future binary response, also include the Bernoulli draw. For a known person, state how uncertainty in their estimated effect enters the interval. See [bootMer](https://lme4.github.io/lme4/reference/bootMer.html).
