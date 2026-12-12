# Survey regression and reporting

Read for associations or contrasts under an established probability-sample design. To reproduce these examples, follow the linked data setup and design declaration under [A synthetic Taylor design](design-and-domains.md#a-synthetic-taylor-design) to create `survey_design`.

## Fit on the design

`svyglm()` uses a design-based covariance. Its default Gaussian family models the continuous outcome with an identity link. Ordinary weighted least squares can yield the same point estimates with different SEs, df and inference.

```r
library(survey)

survey_linear_fit <- svyglm(score ~ x, design = survey_design)
nobs(survey_linear_fit)
parameters::model_parameters(survey_linear_fit)
```

A `df.resid` override in `summary()` changes that display. Check the reference df again in any separately extracted interval or test. For a joint design-based test of a multi-parameter term, consider `regTermTest()` with the appropriate reference distribution.

The model uses all 32 records and has residual df 5. `model_parameters()` reproduces the default design-based Wald inference in native `summary()` and `confint()` for this fit. Assess the df choice explicitly, particularly with few PSUs or individual-level covariates. When changing the class, covariance, df or interval method, verify agreement in the inspection session before adopting a formatted view. For a multi-parameter term, `regTermTest()` supplies a design-based global Wald test by default.

## A binary model

For a 0/1 event use a logit mean model. `quasibinomial()` avoids a warning about non-integer weighted successes; it does not justify treating sampling weights as frequency counts. Survey robust covariance still determines uncertainty.

```r
survey_binary_fit <- svyglm(
  event ~ x,
  design = survey_design,
  family = quasibinomial()
)
parameters::model_parameters(survey_binary_fit, exponentiate = TRUE)
```

`quasibinomial()` uses the logit link by default. The exponentiated intercept is the baseline odds, and the exponentiated slope is an odds ratio per unit of `x`. Probability contrasts require a specified covariate distribution, averaging weights and design covariance. Verify that any prediction package preserves the intended population estimand and design-based uncertainty for the chosen averaging operation.

For a domain model, use the established subset design. Count model-complete cases within that domain and state which nonresponse assumptions support interpretation. Do not use ordinary Pearson chi-square or t-tests for survey comparisons; use the relevant native `svychisq()`, `svyttest()` or `regTermTest()` procedure with its documented correction.

## Diagnose the actual problem

Inspect convergence, event coding, separation, influential PSUs, domain support, effective df and mean-model form. Residual plots may help identify a pattern, but iid residual-test p-values do not validate a design. Survey regression does not cure measurement error, confounding or informative outcome nonresponse.

Report model sample N separately from unweighted descriptive/domain N and estimated population totals. Keep sampling design, variance method, coefficient/contrast scale and uncertainty choice in the table or accompanying text. Do not infer causality from adjustment alone.

For requested publication tables, `gtsummary::tbl_svysummary()` can summarize a supported design and `tbl_regression()` may format a model. Verify the actual statistic, denominator and SE/interval used; weighted N and unweighted N must have distinguishable labels. These optional table APIs are not part of the numerical support claim. Likewise, survey AIC and model tests have design-specific definitions; do not feed them into an ordinary-model ranking pipeline without checking comparability.

## Sources and checks

The primary [survey manual](https://cran.r-project.org/web/packages/survey/refman/survey.html) documents `svyglm`, `confint.svyglm`, `regTermTest`, `svychisq` and `svyttest`. Also see [parameters class-specific extraction](https://easystats.github.io/parameters/reference/model_parameters.html) and [gtsummary survey summaries](https://www.danieldsjoberg.com/gtsummary/reference/tbl_svysummary.html).

The [validation runner](../../../tests/numerical-validation.R) checks native and formatted agreement and compares the design-based fit with an ordinary weighted `lm()`. See the [validation record](../../../docs/validation.md) for the scope of the reviewed cases.
