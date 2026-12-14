# Linear models, covariance and adjusted contrasts

Read for ordinary independent-observation linear models and interactions. Decide whether the target is a coefficient, a specified covariate contrast or a prediction. An adjusted association is not automatically a causal effect.

## Fit and inspect a visible model

Prespecify the adjustment set from subject knowledge and design. Check functional form instead of categorizing continuous predictors by convenience. Compare models on a common outcome/sample when comparison requires it; a different complete-case set can change the estimand. Keep the number excluded and reasons visible.

Use one row per independent observation with `score`, `baseline` and `group`, with Control as the reference group here. For a runnable example, create `linear_data` with the [linear interaction setup](example-data.md#linear-interaction). In the model, `groupProgram` is the Program-minus-Control difference at baseline zero, and that difference varies with baseline.

```r
linear_sample <- linear_data |>
  tidyr::drop_na(score, baseline, group)

linear_fit <- lm(score ~ baseline * group, data = linear_sample)
nobs(linear_fit)
parameters::model_parameters(linear_fit)
performance::model_performance(linear_fit, metrics = c("R2", "RMSE"))
```

Compare the model count with the eligible records in `linear_data` and inspect which model variables caused exclusions. The example uses all 40 rows. R-squared and in-sample RMSE describe the fitted sample. RMSE uses a different denominator from the residual standard error.

### Inspect the residual pattern by group

Use the fitted model's data to see whether residual spread changes across fitted values or groups.

```r
library(ggplot2)

ggplot(broom::augment(linear_fit), aes(.fitted, .resid, colour = group)) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = 2) +
  labs(x = "Fitted score", y = "Residual", colour = "Group") +
  theme_minimal()
```

Use `plot(linear_fit, which = 2)` for normal Q–Q behavior and `plot(linear_fit, which = 5)` to examine leverage and influence. To locate records behind an unusual pattern, `broom::augment(linear_fit)` supplies `.std.resid`, `.hat` and `.cooksd`. Trace rows back to the fitted sample. For an optional panel, check that `see` is available for `performance::check_model()`. Investigate influential records in their sampling and measurement context before considering exclusions.

If a new specification addresses a residual pattern, repeat the relevant diagnostic on the same observations before saying the pattern improved. For example, compare `plot(first_fit, which = 1)` and `plot(revised_fit, which = 1)` on comparable scales for curvature. Better overall fit alone cannot show where the residual pattern changed.

## A deliberate covariance choice

HC3 is an option for heteroskedasticity with independent units. It changes covariance and associated inference without refitting the mean model. It does not fix omitted nonlinear structure, clustering, selection bias or the sampling design. Small-sample t reference choices remain approximations for robust covariance.

```r
linear_vcov_hc3 <- sandwich::vcovHC(linear_fit, type = "HC3")
parameters::model_parameters(linear_fit, vcov = linear_vcov_hc3)
```

`parameters` uses residual-df intervals by default for this `lm` with or without the supplied HC3 covariance. Keep the chosen covariance in downstream contrasts. Cross-check the printed table against native inference in the inspection session when adapting the covariance or interval method. Cluster-robust procedures need declared independent clusters and suitable finite-cluster inference. Probability samples need the survey design.

## Contrasts at named baseline values

Use the fit and HC3 covariance above. The figures use ggplot2 from the residual plot section.

Averaging an interacting effect without specifying the target can conceal the question. Choose moderator values with substantive meaning and check their support within each relevant group or covariate combination in the analyzed sample. A pooled range can hide poor overlap. Here both groups have observations at each chosen baseline value of -1, 0 and 1, and there are no other factors to average over. The three prespecified Program-minus-Control contrasts form one family with Bonferroni-adjusted intervals and p-values.

```r
library(emmeans)

# The three baseline-specific contrasts form one adjustment family.
linear_contrast_table <- linear_fit |>
  emmeans(
    ~ group | baseline,
    at = list(baseline = c(-1, 0, 1)),
    vcov. = linear_vcov_hc3
  ) |>
  contrast("trt.vs.ctrl", ref = "Control") |>
  summary(by = NULL, infer = c(TRUE, TRUE), adjust = "bonferroni")
linear_contrast_table

ggplot(linear_contrast_table, aes(baseline, estimate)) +
  geom_hline(yintercept = 0, linetype = 2) +
  geom_pointrange(aes(ymin = lower.CL, ymax = upper.CL)) +
  labs(
    x = "Baseline value",
    y = "Program minus Control",
    caption = "HC3 covariance; simultaneous 95% Bonferroni intervals"
  ) +
  theme_minimal()
```

Providing `ref = "Control"` preserves the direction even if the group levels are reordered. For a model with more than two groups, specify which treatment comparisons belong to the family. Here `by = NULL` tells `summary()` to adjust over all three baseline values together. For averaging over an interacting factor see [unequal cohorts](#averaging-over-unequal-cohorts). `marginaleffects` is an alternative for averages over explicit rows and counterfactual comparisons. Check its installed class support, averaging weights and covariance propagation before using it.

## Conditional slopes and their difference

The same interaction also makes the baseline slope conditional on group. With treatment coding, the Control slope is the `baseline` coefficient. The Program slope adds `baseline:groupProgram`, which is the Program-minus-Control slope difference. The two slopes and their difference are in score units per baseline unit. Report the slope difference directly if the question is whether slopes differ. Comparing the significance of each slope against zero answers a different question.

```r
linear_slopes <- emtrends(
  linear_fit,
  ~group,
  var = "baseline",
  vcov. = linear_vcov_hc3
)
linear_slope_table <- confint(linear_slopes, adjust = "none")
linear_slope_table

linear_slopes |>
  contrast("trt.vs.ctrl", ref = "Control") |>
  summary(infer = c(TRUE, TRUE), adjust = "none")

ggplot(linear_slope_table, aes(group, baseline.trend)) +
  geom_hline(yintercept = 0, linetype = 2) +
  geom_pointrange(aes(ymin = lower.CL, ymax = upper.CL)) +
  labs(
    x = "Group",
    y = "Score change per baseline unit",
    caption = "Pointwise 95% intervals using HC3 covariance"
  ) +
  theme_minimal()
```

When adapting a custom signed contrast, align weights to the group labels in the returned grid. Check the direction from the returned estimates in the inspection session.

The contrast plot addresses group differences at selected baseline values. The slope plot addresses change per baseline unit within group. Use predictions with uncertainty when the question concerns fitted outcome levels. For interacting continuous predictors, evaluate the requested slope or contrast at supported moderator values with `at = list(...)`; a fitted curve over a grid needs the same support checks and a clear label for pointwise or simultaneous intervals.

Standardization is optional. `parameters::model_parameters(..., standardize = "refit")` refits using transformed variables and changes coefficient interpretation. An equivalent reparameterization can preserve fitted means while changing interaction and factor coefficients. Report ordinary identity-link coefficients on their original scale.

HC3 weights squared residual contributions by `(1 - h_ii)^(-2)`. It changes uncertainty, not fitted coefficients; it does not guarantee every SE exceeds every alternative estimator. Inspect leverage and support rather than treating robust covariance as a cure.

## Averaging over unequal cohorts

Use the [unequal cohort input](example-data.md#unequal-cohorts) to compare adjusted scores at baseline zero. Both groups must use the same target mix. Check the fitted cells before interpreting the interaction. This example uses the ordinary model covariance and pointwise t intervals.

```r
library(emmeans)
library(ggplot2)

cohort_fit <- lm(score ~ baseline + group * cohort, data = cohort_data)
with(model.frame(cohort_fit), table(cohort, group, baseline))
cohort_grid <- ref_grid(cohort_fit, at = list(baseline = 0))
within_cohort <- emmeans(cohort_grid, ~ group | cohort)
confint(within_cohort)
cohort_differences <- confint(contrast(within_cohort, "trt.vs.ctrl", ref = "Control"))
cohort_differences

balanced <- emmeans(cohort_grid, ~ group, weights = "equal")
observed_mix <- emmeans(cohort_grid, ~ group, weights = "proportional")
confint(observed_mix)
confint(contrast(balanced, "trt.vs.ctrl", ref = "Control"))
mix_difference <- confint(contrast(observed_mix, "trt.vs.ctrl", ref = "Control"))
mix_difference
```

The interaction warning matters. Program exceeds Control by 2 fitted points in Early and 10 in Late. Equal cohort weights give 6 points. For the analyzed mix (36 Early, 12 Late), the adjusted means are 50.75 and 54.75 for Control and Program, a 4-point difference (95% CI 2.81 to 5.19). These are two target populations for one fit. Cohort shares describe the fitted sample and carry no sampling-design correction. Use the covariance of the fitted contrast for uncertainty. Averaging confidence limits or comparing their overlap cannot test a difference.

For a question about variation across cohorts, show the conditional differences first. Identify the average separately and retain its target in the figure.

```r
cohort_display <- dplyr::bind_rows(
  as.data.frame(cohort_differences),
  dplyr::mutate(as.data.frame(mix_difference), cohort = "Analyzed mix (75% Early)")
)

ggplot(cohort_display, aes(estimate, cohort)) +
  geom_vline(xintercept = 0, linetype = 2) +
  geom_pointrange(aes(xmin = lower.CL, xmax = upper.CL)) +
  labs(
    x = "Program minus Control (score points)", y = NULL,
    caption = "Baseline zero, N = 48. Pointwise 95% model-based t intervals."
  ) +
  theme_minimal()
```

## Sources and validation

See [lm](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/lm.html), [parameters ordinary models](https://easystats.github.io/parameters/reference/model_parameters.default.html), [performance](https://easystats.github.io/performance/reference/model_performance.html), [HC covariance](https://sandwich.r-forge.r-project.org/reference/vcovHC.html), [emmeans interactions](https://rvlenth.github.io/emmeans/articles/interactions.html) and [weighting/reference grids](https://rvlenth.github.io/emmeans/articles/basics.html). Harrell's [Regression Modeling Strategies](https://hbiostat.org/rmsc/) supplies methodological context for specification, functional form and model assessment.

The [validation runner](../../../tests/numerical-validation.R) checks the displayed coefficient, fit and contrast results against native inference and direct calculations. See the [validation record](../../../docs/validation.md) for the scope of the reviewed cases.
