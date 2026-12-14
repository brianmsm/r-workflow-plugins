# Synthetic inputs for regression examples

Run the setup for the example you want to reproduce. Each block creates its own input table.

## Linear interaction

At baseline zero the Program-minus-Control difference is 4. The difference increases by 1.5 per baseline unit. The residual spread changes with baseline so the example can illustrate HC3 covariance.

```r
linear_data <- tidyr::expand_grid(
  group = factor(c("Control", "Program"), levels = c("Control", "Program")),
  baseline = seq(-2, 2),
  replicate = 1:4
) |>
  dplyr::mutate(
    score = 40 +
      3 * baseline +
      4 * (group == "Program") +
      1.5 * baseline * (group == "Program") +
      c(-2, -1, 1, 2)[replicate] * (1 + 0.25 * baseline)
  )
```

## Unequal cohorts

A separate synthetic sample has both groups at each baseline in each cohort. Replicate counts give Early three quarters of the records.

```r
cohort_data <- tidyr::expand_grid(
  group = factor(c("Control", "Program")),
  cohort = factor(c("Early", "Late")),
  baseline = -1:1,
  replicate = 1:6
) |>
  dplyr::filter(cohort == "Early" | replicate <= 2) |>
  dplyr::mutate(
    score = 50 + 2 * baseline + 3 * (cohort == "Late") +
      (group == "Program") * (2 + 8 * (cohort == "Late")) +
      c(-1, 1, -2, 2, -3, 3)[replicate]
  )
```

## Binary logit

There are 50 observations per group and covariate value. Event proportions are 0.20 for Control and 0.40 for Program at each value of `x`.

```r
binary_data <- tidyr::expand_grid(
  group = factor(c("Control", "Program"), levels = c("Control", "Program")),
  x = c(-1, 1),
  row = 1:50
) |>
  dplyr::mutate(
    event = as.integer(row <= dplyr::if_else(group == "Control", 10, 20))
  )
```

## Poisson counts

Each observation has positive exposure. The generating rates are 2 and 3 events per unit of exposure for Control and Program, respectively.

```r
set.seed(6301)
count_data <- tidyr::expand_grid(
  group = factor(c("Control", "Program"), levels = c("Control", "Program")),
  exposure = c(1, 2, 3),
  replicate = 1:12
) |>
  dplyr::mutate(
    events = rpois(
      dplyr::n(),
      lambda = exposure * dplyr::if_else(group == "Control", 2, 3)
    )
  )
```
