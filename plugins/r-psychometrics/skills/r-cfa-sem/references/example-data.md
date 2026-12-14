# Example Data for CFA and SEM

Run the relevant preparation block when you need data to reproduce a recipe. Two-domain CFA uses a shared population specification. Ordered mediation starts from the continuous mediation draw.

## Two-domain CFA population

Run this block first for either CFA example. Both domains have four indicators. The residual covariance between `a2` and `a4` gives the nested comparison a population departure to detect.

```r
population_cfa <- '
  domain_a =~ 0.8*a1 + 0.7*a2 + 0.9*a3 + 0.6*a4
  domain_b =~ 0.9*b1 + 0.7*b2 + 0.8*b3 + 0.6*b4
  domain_a ~~ 1*domain_a
  domain_b ~~ 1*domain_b
  domain_a ~~ 0.35*domain_b
  a1 ~~ 0.36*a1
  a2 ~~ 0.51*a2
  a3 ~~ 0.19*a3
  a4 ~~ 0.64*a4
  b1 ~~ 0.19*b1
  b2 ~~ 0.51*b2
  b3 ~~ 0.36*b3
  b4 ~~ 0.64*b4
  a2 ~~ 0.20*a4
'
```

## Continuous CFA indicators

After the [population block](#two-domain-cfa-population), draw 700 cases and independently remove some `a1` and `b4` values. Use `continuous_items` in the [continuous CFA](continuous-cfa.md). The complete draw also serves checks on ML and MLR point estimation.

```r
set.seed(20331)
continuous_complete <- lavaan::simulateData(
  population_cfa,
  sample.nobs = 700
) |>
  tibble::as_tibble()
continuous_items <- continuous_complete
continuous_items$a1[sample.int(700, 60)] <- NA_real_
continuous_items$b4[sample.int(700, 45)] <- NA_real_
```

## Ordered CFA indicators

After the [population block](#two-domain-cfa-population), draw 1,000 cases and divide each continuous latent response at three fixed thresholds. Use `ordinal_cfa_items` in the [ordered-item CFA](ordinal-cfa.md).

```r
set.seed(20341)
ordinal_cfa_items <- lavaan::simulateData(
  population_cfa,
  sample.nobs = 1000
) |>
  tibble::as_tibble() |>
  dplyr::mutate(dplyr::across(
    dplyr::everything(),
    ~ cut(
      .x,
      breaks = c(-Inf, -0.9, -0.1, 0.6, Inf),
      labels = FALSE
    )
  ))
```

## Observed-path data

Use `practice_data` in the [observed-path example](basic-sem.md#observed-path-example) and the [multiple-route example](basic-sem.md#several-routes-from-the-same-exposure-to-the-same-outcome). The same 500 complete records let you trace the indirect effect through preparation overall and then account separately for the two single-mediator routes and the serial route through preparation and practice.

```r
set.seed(20353)
practice_data <- tibble::tibble(access = rnorm(500)) |>
  dplyr::mutate(
    preparation = 0.45 * access + rnorm(500),
    practice = 0.30 * access + 0.40 * preparation + rnorm(500),
    score = 0.15 * access + 0.35 * preparation + 0.50 * practice + rnorm(500)
  )
```

## Latent SEM data

Use `latent_data` in the [latent SEM example](basic-sem.md#confirmatory-latent-sem-example). Each of the two latent variables has three simulated continuous indicators.

```r
set.seed(20352)
latent_predictor <- rnorm(750)
latent_middle <- 0.50 * latent_predictor + rnorm(750)
latent_outcome <- 0.40 * latent_middle + 0.25 * latent_predictor + rnorm(750)
latent_data <- tibble::tibble(
  predictor = latent_predictor,
  m1 = latent_middle + 0.7 * rnorm(750),
  m2 = 0.8 * latent_middle + 0.8 * rnorm(750),
  m3 = 1.1 * latent_middle + 0.6 * rnorm(750),
  y1 = latent_outcome + 0.7 * rnorm(750),
  y2 = 0.9 * latent_outcome + 0.8 * rnorm(750),
  y3 = 0.8 * latent_outcome + 0.8 * rnorm(750)
)
```

## Continuous mediation data

Use `mediation_data` for [continuous derived-effect inference](indirect-effects-inference.md#delta-and-monte-carlo-intervals). The mediator has a skewed disturbance and three continuous indicators.

```r
set.seed(20354)
n <- 450L
x <- rnorm(n)
middle <- 0.40 * x + 0.7 * (rchisq(n, df = 3) - 3) / sqrt(6)
y <- 0.35 * middle + 0.15 * x + rnorm(n)
mediation_data <- tibble::tibble(
  x,
  y,
  m1 = middle + 0.65 * rnorm(n),
  m2 = 0.8 * middle + 0.60 * rnorm(n),
  m3 = 1.1 * middle + 0.65 * rnorm(n)
)
```

## Ordered mediation data

First prepare the [continuous mediation data](#continuous-mediation-data). This block orders the three indicators and the outcome using fixed thresholds while preserving the continuous predictor. Use `ordinal_mediation_data` for the [ordered bootstrap comparison](indirect-effects-inference.md#ordinary-bootstrap-and-the-global-fit-test).

```r
ordinal_mediation_data <- mediation_data
ordered_names <- c("m1", "m2", "m3", "y")
ordinal_mediation_data[ordered_names] <- lapply(
  ordinal_mediation_data[ordered_names],
  function(z) {
    ordered(cut(z, breaks = c(-Inf, -0.7, 0, 0.8, Inf), labels = FALSE))
  }
)
```

## Observed moderation data

Use `moderation_data` in the [conditional effects example](indirect-effects-inference.md#conditional-indirect-effects-and-contrasts). The simulated moderator changes the first-leg slope. The analysis block computes the observed product term from `x` and `w`.

```r
# Recreate the predictor for this example in a fresh session.
set.seed(20354)
n <- 450L
x <- rnorm(n)

set.seed(20359)
w <- rnorm(n)
xw <- x * w
m <- 0.4 * x + 0.2 * w + 0.25 * xw + rnorm(n)
outcome <- 0.5 * m + 0.15 * x + 0.1 * w + 0.1 * xw + rnorm(n)
moderation_data <- tibble::tibble(x, w, m, outcome)
```

## General and specific factors

For the [orthogonal bifactor](general-factors.md), simulate continuous responses to 16 items with unit-variance independent factors, distinct loading profiles and independent errors.

```r
library(lavaan)
set.seed(1047)
population_bi <- '
  g =~ .6*a1 + .5*a2 + .7*a3 + .4*a4 +
       .5*b1 + .7*b2 + .4*b3 + .6*b4 +
       .6*c1 + .4*c2 + .5*c3 + .7*c4 +
       .7*d1 + .6*d2 + .4*d3 + .5*d4
  A =~ .4*a1 + .6*a2 + .3*a3 + .5*a4
  B =~ .5*b1 + .3*b2 + .6*b3 + .4*b4
  C =~ .4*c1 + .5*c2 + .6*c3 + .3*c4
  D =~ .3*d1 + .4*d2 + .5*d3 + .6*d4
'
bi_items <- simulateData(population_bi, orthogonal = TRUE, sample.nobs = 2000)
```

## Four hierarchical domains

For the [second-order and reference-domain models](general-factors.md), the higher factor acts through the four domains. The continuous indicators have independent errors.

```r
library(lavaan)
set.seed(1048)
population_hierarchy <- '
  A =~ .8*a1 + .7*a2 + .8*a3 + .7*a4
  B =~ .7*b1 + .8*b2 + .7*b3 + .8*b4
  C =~ .8*c1 + .7*c2 + .7*c3 + .8*c4
  D =~ .7*d1 + .8*d2 + .8*d3 + .7*d4
  g =~ .7*A + .8*B + .6*C + .7*D
'
domain_items <- simulateData(
  population_hierarchy,
  standardized = TRUE,
  sample.nobs = 1500
)
```

## Exploratory predictors

For [structural ESEM](structural-esem.md), simulate two correlated factors with cross-loadings and a continuous outcome.

```r
library(lavaan)
set.seed(1049)
population_esem <- '
  A =~ .8*a1 + .7*a2 + .7*a3 + .6*a4 + .25*b3
  B =~ .8*b1 + .7*b2 + .7*b3 + .6*b4 + .2*a2
  A ~~ .3*B
  y ~ .45*A + -0.3*B
'
responses <- simulateData(
  population_esem,
  standardized = TRUE,
  sample.nobs = 1200
)
```

## Ordered bifactor indicators

After the [continuous bifactor draw](#general-and-specific-factors), discretize each response into four ordered categories for the [ordinal model](general-factors.md#ordered-bifactor).

```r
ordered_bi <- as.data.frame(lapply(
  bi_items,
  cut,
  breaks = c(-Inf, -.5, 0, .5, Inf),
  labels = FALSE
))
```
