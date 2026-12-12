# Example data

Run the block for the example you want to reproduce, then continue in the linked analysis. Each preparation can run independently in a fresh R session.

## Continuous indicators

Create `efa_items` for [continuous retention and EFA](retention-and-psych.md). The two correlated factors have four continuous indicators each.

```r
set.seed(20311)
population_efa <- '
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
'
efa_items <- lavaan::simulateData(
  population_efa,
  sample.nobs = 600
)
```

## Ordinal indicators

Create `ordinal_items` for [ordinal EFA](ordinal-lavaan.md). The three thresholds turn each latent response into four ordered categories.

```r
library(dplyr)

set.seed(20321)
latent_a <- rnorm(800)
latent_b <- 0.35 * latent_a + sqrt(1 - 0.35^2) * rnorm(800)
ordinal_items <- tibble(
  a1 = 0.8 * latent_a + 0.6 * rnorm(800),
  a2 = 0.7 * latent_a + sqrt(0.51) * rnorm(800),
  a3 = 0.9 * latent_a + sqrt(0.19) * rnorm(800),
  a4 = 0.6 * latent_a + 0.8 * rnorm(800),
  b1 = 0.9 * latent_b + sqrt(0.19) * rnorm(800),
  b2 = 0.7 * latent_b + sqrt(0.51) * rnorm(800),
  b3 = 0.8 * latent_b + 0.6 * rnorm(800),
  b4 = 0.6 * latent_b + 0.8 * rnorm(800)
) |>
  mutate(across(
    everything(),
    ~ as.integer(cut(
      .x,
      breaks = c(-Inf, -0.9, -0.1, 0.6, Inf),
      labels = FALSE
    ))
  ))
```
