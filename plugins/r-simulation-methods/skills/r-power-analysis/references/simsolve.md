# Search for a power target with SimSolve

Use [SimSolve](https://philchalmers.github.io/SimDesign/reference/SimSolve.html) when a simulation must locate a single crossing. Each design row has exactly one unknown (`NA`). The summary returns one numeric criterion on the scale of `b`. Check the planned test and the denominator before searching. A success-only criterion can suggest a different sample size from the probability of obtaining a usable rejection.

This benchmark uses independent normal observations, known SD 1 and a one-sided test of zero at alpha .05. It has an exact solution so a wrong search is detectable. Prefer the analytical result for this design.

```r
library(SimDesign)
Generate <- function(condition, fixed_objects) {
  rnorm(condition$n, mean = condition$delta)
}
Analyse <- function(condition, dat, fixed_objects) {
  as.numeric(mean(dat) * sqrt(condition$n) > qnorm(0.95))
}
Summarise <- function(condition, results, fixed_objects) {
  mean(as.numeric(results))
}

endpoints <- createDesign(n = c(12L, 90L), delta = 0.4)
pilot <- runSimulation(
  design = endpoints,
  replications = 100L,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  seed = genSeeds(endpoints, iseed = 644L),
  save = FALSE,
  resume = FALSE,
  max_errors = 1L,
  control = list(stop_on_fatal = TRUE)
)
pilot
```

Here `Analyse` always returns one binary decision and `results` is an atomic vector. Verify that endpoint estimates bracket .80 with adequate separation for their Monte Carlo error. If they do not, change the interval or precision before solving.

```r
search <- createDesign(n = NA_integer_, delta = 0.4)
set.seed(547)
solution <- SimSolve(
  design = search,
  interval = c(12, 90),
  b = 0.80,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  integer = TRUE,
  save = FALSE,
  resume = FALSE,
  max_errors = 1L,
  control = list(stop_on_fatal = TRUE)
)
summary(solution, reps.cutoff = 0)
```

Inspect the evaluated sizes, replication budget, stopping reason and prediction interval. In SimDesign 2.28 `terminated_early` can indicate that the search met its stopping criterion. Even with integer evaluations the estimated root may be fractional. Check the proposed integer and its neighbors independently.

```r
sizes <- ceiling(solution$n) + (-1:1)
tibble::tibble(n = sizes, power = pnorm(sqrt(sizes) * 0.4 - qnorm(0.95)))
```

For this benchmark 38 falls short and 39 exceeds .80. When no analytical check exists, use a fresh fixed-budget simulation near the crossing, including the null and a precision target that can distinguish the candidates. Report unresolved choices if simulation noise still spans the target.
