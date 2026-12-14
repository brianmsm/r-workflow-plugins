# Imputation specification with mice

## Data and model

Start with an eligible, single-level analysis table in which each row is one independent unit. Identify targets, valid types, factor levels and structural constraints. Keep analysis variables, including the outcome when imputing predictors for inference. Consider auxiliaries with observed information about the missingness or the incomplete values. Record where prediction of outcomes for new cases would require a different input policy. Exclude row identifiers from imputation and prediction.

Specify the conditional model for each target. For example, `pmm` draws observed donor values for a numeric variable, `norm` draws from a Gaussian regression, `logreg` models a binary factor, and `polyreg` and `polr` apply to unordered and ordered factors with more than two levels. Check the actual support, sparse cells and donor overlap. With the default one-variable blocks, the predictor matrix has targets in rows and predictors in columns. Review formula-specific predictors too when using `formulas`. [mice documentation](https://amices.org/mice/reference/mice.html), [van Buuren and Groothuis-Oudshoorn (2011)](https://doi.org/10.18637/jss.v045.i03), [White, Royston and Wood (2011)](https://doi.org/10.1002/sim.4067)

Plan for the substantive model before imputing. Passive imputation can recompute a deterministic transform during the chain to maintain algebraic consistency. Review its visit order and predictor dependencies to avoid circularity. With incomplete variables in substantive interactions or nonlinear terms, ensure the conditional imputation models preserve those relationships. Multiplying completed columns afterwards only restores the arithmetic. Consider a supported substantive-model-compatible procedure for these models and verify its assumptions and diagnostics separately. [Bartlett et al. (2015)](https://doi.org/10.1177/0962280214521348)

## Editable example

The synthetic data have an observed group, auxiliary measurement and binary outcome. Baseline and follow-up score are masked using only the observed auxiliary and group, respectively. All 320 rows are eligible. The additive analyses target the group coefficients adjusted for baseline. Use `mice` for imputation and `dplyr` for preparation.

```r
library(dplyr)
library(mice)

set.seed(412)
n <- 320
group <- factor(sample(c("Control", "Program"), n, replace = TRUE))
program <- as.integer(group == "Program")
auxiliary <- rnorm(n)
baseline <- 10 + 1.2 * auxiliary + rnorm(n, sd = 2)
score <- 30 + 2 * program + 0.8 * baseline + 0.5 * auxiliary + rnorm(n, sd = 3)
event <- rbinom(n, 1, plogis(-1 + 0.6 * program + 0.14 * (baseline - 10)))

records <- tibble(
  id = seq_len(n),
  group,
  auxiliary,
  baseline = replace(baseline, runif(n) < plogis(-1.3 + 0.7 * auxiliary), NA),
  score = replace(score, runif(n) < plogis(-1.5 + 0.9 * program), NA),
  event
)

imputation_data <- records |>
  select(-id)
```

Predict baseline from group, auxiliary, score and event using donors. Use a Gaussian conditional regression for the unbounded follow-up score. [make.method](https://amices.org/mice/reference/make.method.html) already selects predictive mean matching for the incomplete numeric baseline and skips the complete variables. Change only the score method. The default predictor matrix includes every other variable for each target here. Here `m = 40` supplies draws for the example and `maxit = 15` supplies chain sweeps for the diagnostic plots. Use a fixed seed for a reproducible fit.

```r
imputation_methods <- make.method(imputation_data)
imputation_methods["score"] <- "norm"

imputations <- mice(
  imputation_data,
  method = imputation_methods,
  m = 40,
  maxit = 15,
  seed = 629,
  printFlag = FALSE
)
```

When restricting predictors, prepare `make.predictorMatrix(data)` and change the relevant rows or columns **before** calling `mice()`. Supply `where` for eligible cells and `blots` for block-specific options when needed. Use `complete()` to retrieve draws. To change the imputation model, revise the inputs and refit. Editing stored imputations, methods or predictor matrices on a finished `mids` object cannot reproduce that refit.

## Diagnostics and run length

Use the missingness pattern counts and group comparison to locate missing information. Use the chain means and spreads to look for persistent trends, separation or poor mixing. Compare observed and imputed distributions in relevant strata and check bounds, combinations and sparse levels in completed draws. Distributions can differ when groups or predictors of missingness differ. Inspect the event log for dropped predictors, collinearity and other estimation changes. Resolve consequential events and rerun before interpreting pooled estimates. [Trace plots](https://amices.org/mice/reference/mids.html#plot), [Density plots](https://amices.org/mice/reference/densityplot.mids.html)

```r
md.pattern(imputation_data, plot = FALSE)
with(imputation_data, table(group, score_missing = is.na(score)))

plot(imputations)
densityplot(imputations, ~ baseline + score)
imputations$loggedEvents
```

Use chain stability to choose iterations. Use the primary estimand's fraction of missing information and desired Monte Carlo precision to choose the number of imputations. For the pooled estimate, `sqrt(B / m)` approximates the Monte Carlo SE given the observed data when draws are effectively independent. For reproducible SEs or limits, assess those quantities across seeds or plan the final `m` from a pilot. Increasing `m` reduces simulation noise but leaves uncertainty due to the missing information. Proceed to [pooling](pooling-and-reporting.md#ordinary-regressions) when the diagnostics support it. [von Hippel (2020)](https://doi.org/10.1177/0049124117747303)

## Structural missingness

For a target defined in an eligible subgroup, prepare the subgroup first when it suffices for the analysis. If the full table must stay aligned, mark imputable cells with `where` for methods that support it. Keep structurally undefined columns out of predictor sets where those values are unavailable. A downstream formula can still discard records with structural NAs, so check the intended sample again.

In this standalone synthetic example, only attendees can have a session rating. The two missing attendee ratings use random observed attendee ratings as draws because the example has no predictors. Preserve the two undefined nonattendee ratings. `complete()` here displays one draw to inspect cell eligibility.

```r
library(mice)

session <- tibble::tibble(
  attended = c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE),
  rating = c(2, 4, NA, 3, 5, NA, NA, NA)
)
rating_where <- is.na(session)
rating_where[!session$attended, "rating"] <- FALSE
rating_predictors <- make.predictorMatrix(session)
rating_predictors[,] <- 0L

ratings <- mice(
  session,
  method = c(attended = "", rating = "sample"),
  predictorMatrix = rating_predictors,
  where = rating_where,
  m = 5,
  maxit = 1,
  seed = 204,
  printFlag = FALSE
)
complete(ratings, 1)
```
