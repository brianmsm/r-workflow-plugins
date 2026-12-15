---
name: r-regression-analysis
description: "Use to specify, diagnose and interpret ordinary linear, binary logistic, ordinal, multinomial, Poisson or quasi-Poisson regression in R, including interactions, estimated marginal means and adjusted contrasts. Route probability samples to r-survey-analysis and latent-variable models to a measurement/SEM workflow."
---

# Regression Analysis

For a research script, use `r-analytic-coding-principles` when available to decide which checks belong in the delivered code.

## Specify the analysis

1. Identify the observational unit and the target of description, association, prediction or causal inference. Specify the requested coefficient, contrast or prediction and the population it describes. A successful fit cannot establish causal identification.
2. Check sampling and dependence before choosing the estimator. Use `r-survey-analysis` for probability-sample inference. Passing sampling weights to `lm()` loses the complex design. Account for repeated or clustered observations and use `r-mixed-models` for random effects when available.
3. Record outcome coding, predictor units, reference levels and the rationale for adjustment. Choose family, link and any offset from the response and exposure process. Specify functional forms and interactions explicitly. Avoid convenience splits of continuous predictors, univariate significance screening and automatic searches that replace substantive choices.
4. Define eligibility and missing-data handling for each model. Count exclusions and their reasons using the variables the fit actually uses. For single-level imputation, use `r-missing-data` when available.

## Fit model by model

Keep each sample, formula, consequential settings and useful console output beside its fitting call. Follow the requested or established preparation style (including base R or data.table). Default to tidyverse for tables and ggplot2 for editable displays.

For observed moderation, fit an explicit interaction. Check support at each chosen moderator value within the groups being compared. Carry the chosen coefficient covariance into the intervals.

| Model or question | Decision and worked example |
| --- | --- |
| Linear interaction | Use [HC3, slopes, adjusted contrasts and interval plots](references/linear-models-and-contrasts.md) to propagate a covariance choice. If slopes are being compared, estimate their difference directly. |
| Binary logit | Confirm which event is modeled and check for separation even if the fit converged. See [event counts and conditional log odds](references/binary-and-count-models.md#binary-logistic-regression). |
| Probability difference, including within an interaction | Exponentiating a difference of two logits gives an odds ratio. For a [difference at a specified profile](references/binary-and-count-models.md#a-probability-difference), apply `emmeans::regrid(binary_grid, transform = "response")` to the fitted logit means grid before subtracting. |
| Count or rate | For a rate, retain counts and use `offset(log(exposure))` with finite positive exposure. See [Poisson rates and quasi-Poisson uncertainty](references/binary-and-count-models.md) for dispersion and exposure choices. |
| More than two categories | Justify the category order or name the nominal reference. See [ordinal and multinomial checks](references/categorical-outcomes.md) for sparse cells, proportional odds and category predictions. |

Show the output that answers the question directly. A native `summary()` can suffice.

- **Coefficients and intervals.** Start with `parameters::model_parameters()` for supported classes. Preserve the requested scale, covariance and interval method. Explain consequential defaults in prose.
- **Fit metrics.** Start with `performance::model_performance()` for the requested metrics. Check outcome, sample and likelihood compatibility before ranking fits by AIC or R². Quasi-Poisson has no ordinary likelihood AIC.
- **Adjusted levels and differences.** Prefer supported `emmeans` or `marginaleffects` calls. For a profile, specify the covariate settings. For marginal means, define the grid or rows, target weights and scale of averaging. Under a nonlinear link, average response predictions for a mean response. Back-transforming an average linear predictor can change the answer.
- **Interactions.** Show the conditional estimates before an average that conceals variation. See [equal versus fitted-sample cohort weights](references/linear-models-and-contrasts.md#averaging-over-unequal-cohorts). For a claim about variation, estimate the difference between contrasts or slopes with its own uncertainty.

## Diagnose and communicate

In the inspection session, check convergence, rank, separation, functional form, residual patterns, influence and dispersion as applicable. Use a class-appropriate plot or `performance::check_model()` to investigate suspected problems. A diagnostic p-value alone cannot select or certify a model. When changing a display, verify estimates, standard errors, degrees of freedom and intervals against the intended inference.

Include additional models, plots or diagnostics in the script when they inform interpretation or a requested comparison. Report the fitted sample, formula, family, link, adjustment set, scale, uncertainty method and material limitations. Label conditional coefficients, predictions at stated settings and population averages distinctly.

Answer in outcome units where possible. Name who is compared with whom, what varies or stays fixed and how large a difference the interval allows. For adjusted levels, plot fitted means or category probabilities across supported profiles. For a comparison, plot the signed contrast around zero or the ratio around one, with its own limits. Keep exposure constant for rate comparisons. Raw group trends cannot stand in for adjusted predictions.

Reuse the verified result and limits for prose, figures and tables. Preserve grid labels, averaging weights and pointwise or simultaneous coverage when handing off to `r-research-visualization` or `r-statistical-tables`.

## Boundaries

Mediation requires temporal and causal assumptions and an interval for the indirect quantity. Separate significant regressions cannot establish mediation. Use the technical CFA/SEM capability for path or latent models when available. Measurement modeling and Monte Carlo execution remain separate tasks.

Negative-binomial, zero-inflated, hurdle, survival and advanced causal workflows need separate validation before claiming support.
