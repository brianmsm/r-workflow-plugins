# Example data

Run the block for the example you want to reproduce, then continue in the linked analysis. Each preparation can run independently in a fresh R session.

## Raw item responses

Create `items_raw` for [keying and alpha](items-and-consistency.md). The synthetic responses to q3 and q6 follow the opposite key direction. Some rows omit one or more answers, including one respondent with no answers.

```r
library(dplyr)

set.seed(20301)
trait <- rnorm(480)
items_positive <- tibble(
  q1 = 0.8 * trait + rnorm(480),
  q2 = 0.7 * trait + rnorm(480),
  q3 = 0.9 * trait + rnorm(480),
  q4 = 0.6 * trait + rnorm(480),
  q5 = 0.8 * trait + rnorm(480),
  q6 = 0.7 * trait + rnorm(480)
) |>
  mutate(across(
    everything(),
    ~ as.integer(cut(
      .x,
      breaks = c(-Inf, -1, -0.3, 0.4, 1.2, Inf),
      labels = FALSE
    ))
  ))

items_raw <- items_positive |>
  mutate(q3 = 6L - q3, q6 = 6L - q6)
items_raw$q2[1:30] <- NA_integer_
items_raw$q5[21:50] <- NA_integer_
items_raw[51, ] <- NA_integer_
```

## Congeneric indicators

Create both tables for [model-based reliability](model-based-reliability.md). Six indicators have unequal loadings. Cutting the same responses at three thresholds produces the ordered example.

```r
set.seed(20305)
population_reliability <- '
  trait =~ 0.8*q1 + 0.7*q2 + 0.65*q3 + 0.9*q4 + 0.6*q5 + 0.75*q6
  trait ~~ 1*trait
  q1 ~~ 0.36*q1
  q2 ~~ 0.51*q2
  q3 ~~ 0.5775*q3
  q4 ~~ 0.19*q4
  q5 ~~ 0.64*q5
  q6 ~~ 0.4375*q6
'
reliability_continuous <- lavaan::simulateData(
  population_reliability,
  sample.nobs = 650
)

reliability_ordinal <- reliability_continuous |>
  dplyr::mutate(dplyr::across(
    dplyr::everything(),
    ~ as.integer(cut(
      .x,
      breaks = c(-Inf, -1, -0.2, 0.7, Inf),
      labels = FALSE
    ))
  ))
```
