# Binary and count models

Read for ordinary independent-observation binary logit or Poisson models. Validate outcome coding and the response process before fitting. This reference does not certify ordinal, multinomial, negative-binomial, zero-inflated, hurdle or survey models.

## Binary logistic regression

For a 0/1 outcome, 1 is the modeled event. A factor outcome's first level represents failure in native binomial GLMs; make this choice explicit. Check events/non-events, sample selection, separation, convergence, functional form on the link scale and influential observations. A finite output table alone does not rule out separation. Penalized separation remedies require a separately justified estimator.

`binomial()` uses the logit link by default. Here `ci_method = "normal"` requests Wald intervals; `parameters` would use profile-likelihood intervals by default, which are a different procedure.

Use one row per independent observation with `event`, `group` and `x`. To reproduce the 200-record example with event proportions 0.20 and 0.40, create `binary_data` with the [binary logit setup](example-data.md#binary-logit). The fitted group coefficient is a conditional log odds ratio. Its exponentiated value is an odds ratio.

```r
library(dplyr)

binary_fit <- glm(event ~ group + x, data = binary_data, family = binomial())

model.frame(binary_fit) |>
  summarise(n = n(), events = sum(event), nonevents = n - events, .by = group)

parameters::model_parameters(
  binary_fit,
  exponentiate = TRUE,
  ci_method = "normal"
)
performance::model_performance(binary_fit, metrics = c("AIC", "R2"))
```

The fit display gives AIC and Tjur’s R² for this binary logit. Tjur’s R² is the difference in mean fitted probabilities between events and non-events. Use AIC only for comparable likelihoods fitted to the same observations.

Count events in the model frame so the output reflects the records used by the fit. Check omitted records against `binary_data` during sample review. Exponentiated `parameters` intervals transform the link-scale endpoints, and the reported SE is on the odds-ratio scale using the delta method. Native `confint(glm)` can use profiling. If warnings, extreme estimates or near-deterministic fitted probabilities appear, inspect `binary_fit$converged` and the data patterns that predict the event. A converged fit can still have separation, even when each group's marginal table contains both outcomes. Investigate the joint predictor patterns before interpreting the odds ratios. Keep the relevant evidence if the fit is suspect.

### Probabilities at a specified covariate value

With the standard 95% confidence setting, the predictions use the same `x = 0` for both groups. The intervals describe uncertainty in the modeled mean probabilities at that setting. `emmeans` forms the intervals on the logit scale and back-transforms the endpoints. Use `emmip()` with the ggplot engine for an editable figure from the same grid.

```r
library(emmeans)
library(ggplot2)

binary_grid <- emmeans(binary_fit, ~group, at = list(x = 0))
binary_predictions <- confint(binary_grid, type = "response")
binary_predictions

emmip(
  binary_grid,
  ~group,
  type = "response",
  CIs = TRUE,
  engine = "ggplot"
) +
  coord_cartesian(ylim = c(0, 1)) +
  labs(
    x = NULL,
    y = "Event probability",
    caption = "At x = 0 with pointwise 95% Wald intervals back-transformed from log odds"
  ) +
  theme_minimal()
```

In the verification session, check that the plot object inherits from `ggplot` and that the points and interval endpoints agree with the probability table. See [emmeans interaction plots](https://rvlenth.github.io/emmeans/reference/emmip.html).

For an interaction, choose the target scale before probing it. A conditional difference on the logit or log-rate scale exponentiates to an odds ratio or rate ratio, respectively. A probability or rate difference requires taking that contrast after obtaining predictions on the intended scale. A response-scale slope or difference can vary with other covariates even in an additive link-scale model. Specify the supported covariate settings, any averaging distribution and the exposure at which counts are compared. Carry the model coefficient covariance into the slope or contrast interval and make the plotted quantity and interval method explicit.

Avoid treating in-sample classification accuracy or a nonsignificant fit test as adequate validation. Calibration and out-of-sample evaluation matter for a predictive task. Independent Bernoulli observations have variance fixed by their mean; an ordinary binomial dispersion p-value is not a general diagnostic for omitted clustering.

### A probability difference

Back-transforming a logit contrast yields an odds ratio. To compare probabilities at `x = 0`, first regrid the means to the response scale, then form the contrast. Its delta-method normal interval can extend outside the logical range; this is a property to report, not silently clip.

```r
# Regrid before subtracting so the contrast is a probability difference.
binary_grid |>
  regrid(transform = "response") |>
  contrast("trt.vs.ctrl", ref = "Control") |>
  summary(infer = c(TRUE, TRUE), adjust = "none")
```

This is the single prespecified Program-minus-Control contrast. Naming the reference level keeps its direction when the levels are reordered. An average risk difference requires averaging over a specified covariate distribution. Non-collapsibility means conditional and marginal odds ratios can differ without confounding.

## Poisson counts and exposure

For a rate model, check that event counts are nonnegative integers and exposure is finite and positive before fitting. Retain the count as the outcome and the exposure unit in `offset(log(exposure))`. The offset coefficient is fixed at one. Resolve missing or invalid values from the data documentation during sample review.

Use `events`, `exposure` and `group` for each observation. To reproduce the example, create `count_data` with the [Poisson counts setup](example-data.md#poisson-counts).

```r
count_fit <- glm(
  events ~ group + offset(log(exposure)),
  data = count_data,
  family = poisson()
)
parameters::model_parameters(
  count_fit,
  exponentiate = TRUE,
  ci_method = "normal"
)
performance::check_overdispersion(count_fit)

count_newdata <- tibble::tibble(
  group = factor(c("Control", "Program"), levels = levels(count_data$group)),
  exposure = 1
)
predict(count_fit, newdata = count_newdata, type = "response")
```

`poisson()` and `quasipoisson()` use the log link by default. Here `ci_method = "normal"` requests Wald intervals rather than the profile-likelihood intervals that `parameters` uses by default. The group coefficient exponentiates to an incidence-rate ratio; at exposure one the prediction is a count per that exposure unit. Inspect dispersion, residual pattern, zeros and influence against the sampling process. Extra zeros alone do not demonstrate a separate zero-generating mechanism.

If the research analysis chooses a quasi-Poisson variance model, keep it as an explicit alternative. It retains the log mean/offset while estimating a dispersion multiplier; there is no ordinary likelihood AIC to compare with the Poisson fit.

```r
count_quasi_fit <- glm(
  events ~ group + offset(log(exposure)),
  data = count_data,
  family = quasipoisson()
)
parameters::model_parameters(
  count_quasi_fit,
  exponentiate = TRUE,
  ci_method = "residual"
)
```

A dispersion test does not automatically choose this alternative, negative binomial or a hurdle model. Preserve theoretical mean/variance assumptions and explain the changed uncertainty procedure.

## Sources and validation

See native [glm](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/glm.html), [families](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/family.html), [predict.glm](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/predict.glm.html), [parameters transformations](https://easystats.github.io/parameters/reference/model_parameters.default.html), [emmeans transformations](https://rvlenth.github.io/emmeans/articles/transformations.html) and [performance dispersion](https://easystats.github.io/performance/reference/check_overdispersion.html).

The [validation runner](../../../tests/numerical-validation.R) compares logistic odds and probabilities, native covariance and intervals, Poisson count-to-exposure rates and quasi-Poisson dispersion scaling. See the [validation record](../../../docs/validation.md) for the scope of the reviewed cases.
