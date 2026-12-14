# Missingness assumptions and sensitivity

## Choose the primary analysis

For each target analysis, identify the eligible denominator, missingness patterns, observed predictors of nonresponse and plausible unobserved drivers. Inspect group- or visit-specific gaps and summarize recorded reasons. Explicitly identify measurements that are undefined by design. A missingness association can undermine MCAR. A weak association or nonsignificant MCAR test cannot establish MCAR or distinguish MAR from MNAR.

| Assumption | Examine in context |
| --- | --- |
| Missing completely at random (MCAR) | Missingness does not depend on observed or unobserved analysis data. Consider whether collection failures could affect every record in the same way. |
| Missing at random (MAR) | Given relevant observed data, missingness does not additionally depend on the missing values. Name the observed information and include it where the model needs it. |
| Missing not at random (MNAR) | Missingness still plausibly depends on unobserved values given the observed information. State how such dependence could change the estimand and vary the unidentified assumption. |

[Rubin (1976)](https://doi.org/10.1093/biomet/63.3.581), [van Buuren, Flexible Imputation of Missing Data](https://stefvanbuuren.name/fimd/sec-whyandwhen.html)

- **Complete cases.** Count complete records for the actual model variables and inspect their composition. Justify selection for the target. For many correctly specified conditional regressions, complete-case estimation can be valid if response and complete-case status are independent given the modeled covariates, even without MCAR. Marginal quantities can have different requirements. Use the same specification and compare sample and estimates when treating this analysis as sensitivity. [Hughes et al. (2019)](https://doi.org/10.1093/ije/dyz032)
- **Multiple imputation.** Choose it when credible conditional imputation models and observed data can inform the missing values for the target analysis. Use [the specification reference](imputation-specification.md) for ordinary single-level MI.
- **Observed-data likelihood.** Establish the model for observed portions of the records, its distributional assumptions and the conditions for ignorability, including MAR and distinct parameters for the missingness and data models. Hand the actual estimator, likelihood and incomplete predictor handling to the model-owning capability. For example, continuous lavaan ML with `missing = "ml"` can use casewise FIML, but can still drop records with missing fixed exogenous covariates. Verify the estimator, predictor treatment, sample retained and coverage. Changing fixed to random covariates changes the model assumptions. The ordered WLSMV path in lavaan does not support FIML. [lavaan estimators](https://lavaan.ugent.be/tutorial/est.html), [lavaan option reference](https://search.r-project.org/CRAN/refmans/lavaan/html/lavOptions.html), [lavaan categorical data](https://lavaan.ugent.be/tutorial/cat.html)

## Inspect a complete-case comparison

After running the [specification example](imputation-specification.md#editable-example), fit the same score model to complete records. Compare the coefficient and interval with the pooled fit in [ordinary regressions](pooling-and-reporting.md#ordinary-regressions). The counts track the change in analysis sample.

```r
score_complete <- lm(
  score ~ group + baseline,
  data = imputation_data,
  na.action = na.omit
)
nrow(imputation_data)
nobs(score_complete)
parameters::model_parameters(score_complete, ci_method = "residual")
```

## Compare a plausible MNAR scenario

Keep the eligible sample and substantive formula fixed. Choose departures based on plausible missing outcome values after conditioning on observed predictors. Run a range of defensible shifts and compare estimates and intervals with the primary analysis. Report which departures change interpretation. Agreement tests robustness only over the examined assumptions.

After running the [specification example](imputation-specification.md#editable-example) and [ordinary regressions](pooling-and-reporting.md#ordinary-regressions), use the same synthetic setup with an illustrative conditional mean shift of −3 score units for missing follow-up scores. This is roughly one residual SD in the data generator. `mnar.norm` replaces `norm` and supplies the score shift at each imputation iteration. The code retains the other target's method, predictor matrix and substantive analysis. In a real study, elicit conditional shifts on the measurement scale and assess diagnostics under each scenario. [mice NARFCS reference](https://amices.org/mice/reference/mice.impute.mnar.html), [Tompsett et al. (2018)](https://doi.org/10.1002/sim.7643)

```r
mnar_methods <- imputation_methods
mnar_methods["score"] <- "mnar.norm"
mnar_imputations <- mice(
  imputation_data,
  method = mnar_methods,
  blots = list(score = list(ums = "-3")),
  m = 40,
  maxit = 15,
  seed = 629,
  printFlag = FALSE
)

mnar_score_fits <- with(
  mnar_imputations,
  lm(score ~ group + baseline)
)
summary(score_pool, conf.int = TRUE)
summary(pool(mnar_score_fits), conf.int = TRUE)
```
