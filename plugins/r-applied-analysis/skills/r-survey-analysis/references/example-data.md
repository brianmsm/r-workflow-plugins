# Synthetic input for survey examples

Run this block to create `survey_data` for the Taylor design. The two strata reuse PSU IDs, one PSU in each stratum has no domain members, and one domain member in each stratum has a missing recorded score. The Gaussian regression uses the fully observed synthetic outcome `score`. The domain examples use `score_observed`, a version of that outcome with missing records.

```r
survey_data <- tidyr::expand_grid(
  stratum = factor(c("S1", "S2")),
  psu = 1:4,
  person = 1:4
) |>
  dplyr::mutate(
    weight = dplyr::if_else(stratum == "S1", 2, 3),
    x = person + psu / 4,
    score = 10 +
      2 * x +
      3 * (stratum == "S2") +
      c(-4, -1, 2, 5)[psu] +
      c(-1, 1, -0.5, 0.5)[person],
    event = as.integer((person + psu + as.integer(stratum)) %% 3 == 0),
    domain = psu <= 3 & person <= 2,
    score_observed = dplyr::if_else(psu == 3 & person == 2, NA_real_, score)
  )
```
