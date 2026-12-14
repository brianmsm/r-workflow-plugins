# More than two response categories

Use a defensible order for ordinal outcomes. A factor's internal codes do not establish one. For nominal outcomes choose and name the reference category. Check cross-classified counts and separation before interpreting either model. Both examples use aggregated **frequency counts** representing independent observations. They are not probability weights.

## Ordered satisfaction

```r
library(ordinal)

satisfaction <- clm(
  Sat ~ Infl + Type + Cont,
  data = MASS::housing,
  weights = Freq,
  link = "logit"
)
parameters::model_parameters(satisfaction, ci_method = "wald")
```

The output shows cutpoints separately from location coefficients with Wald intervals. The cumulative logit uses threshold minus linear predictor. Positive location coefficients shift probability toward higher categories. For a predictor with a common slope, exponentiating its coefficient gives a higher-versus-lower cumulative odds ratio across cutpoints, holding other predictors fixed.

In the verification session, use `ordinal::convergence(satisfaction)` to check numerical accuracy and Hessian eigenvalues. Investigate sparse cells or implausible thresholds. Inspect category predictions and `nominal_test(satisfaction)` for the proportional odds assumption. For a supported departure, consider a partial proportional odds model and report threshold-specific predictions. Avoid a single common odds ratio for a varying effect.

## Unordered department of application

```r
applications <- as.data.frame(UCBAdmissions)
department <- nnet::multinom(
  Dept ~ Gender,
  data = applications,
  weights = Freq,
  trace = FALSE
)
parameters::model_parameters(department, ci_method = "normal")
predict(
  department,
  tibble::tibble(Gender = c("Male", "Female")),
  type = "probs"
)
```

The coefficient table gives category-specific log odds relative to department A with Wald normal intervals. The probabilities describe the distribution of applications across departments by recorded gender, aggregated over admission status. Compare category probabilities within predictor profiles. In verification, inspect the optimizer code in `department$convergence` and the coefficient covariance with `vcov(department)`. Check predictor scaling and the plausibility of independent alternatives before interpreting relative odds. Use the actual design for repeated choices.

See [ordinal convergence](https://search.r-project.org/CRAN/refmans/ordinal/html/convergence.clm.html), [multinom](https://stat.ethz.ch/R-manual/R-devel/library/nnet/html/multinom.html) and [parameters extraction](https://easystats.github.io/parameters/reference/model_parameters.default.html).
