# Sample Size and Power Examples

Run each section independently. The first two use base R. The latent example requires lavaan.

## Two Independent Means

Plan the equal-allocation, equal-variance two-sample t test for a 4-point difference with a common SD of 10. Use the default two-sample, two-sided test at 5%. The rejection rule includes both tails. Supply several effects only for evaluating power with fixed sample size, not for solving for sample size. The resulting size is analyzable participants per arm. Recheck the integer size, with a sensitivity grid over plausible effects.

```r
plan <- power.t.test(
  delta = 4,
  sd = 10,
  power = 0.8,
  strict = TRUE
)
n_per_arm <- ceiling(plan$n)
effects <- c(3, 4, 5)
sensitivity_power <- power.t.test(
  n = n_per_arm,
  delta = effects,
  sd = 10,
  strict = TRUE
)$power
tibble::tibble(effect = effects, power = sensitivity_power)
n_per_arm
```

This design implies an equal-variance t test, whereas the usual two-sample `t.test()` defaults to Welch. Match the planned test when calculating power. For a paired design use the SD of within-pair differences and count pairs. For regression distinguish an individual coefficient from an omnibus or incremental model test and justify predictor variation, dependence and residual variance. For a logistic model specify the baseline event rate, effect scale and predictor distribution. For a multilevel model vary the number and size of clusters alongside plausible intraclass correlation and the level at which treatment is assigned. [R documentation](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/power.t.test.html)

## Precision for One Mean

Plan a 95% normal interval with half-width at most 2 points for one independent normal sample with known population SD of 10. The width is fixed at each size under this interval method. If SD will be estimated, match the actual t interval and state whether its random width must meet an average-width or probability criterion. With clustering or weighting, use the planned design variance.

```r
population_sd <- 10
target_half_width <- 2
critical_value <- qnorm(0.975)
n_analyzable <- ceiling((critical_value * population_sd / target_half_width)^2)
planned_half_width <- critical_value * population_sd / sqrt(n_analyzable)

expected_retention <- 0.85
n_to_recruit <- ceiling(n_analyzable / expected_retention)
tibble::tibble(n_analyzable, planned_half_width, n_to_recruit)
```

The recruitment count is an expectation-based allowance. A design seeking a specified probability of reaching the analyzable size needs a retention model and a separate calculation. [Kelley, Maxwell and Rausch (2003)](https://pubmed.ncbi.nlm.nih.gov/12971200/)

For precision under a complex sample, specify strata, sampling stages, inclusion probabilities, domain sizes and the planned variance estimator. When simulating, repeat the sampling design and the weighted analysis in each attempt. A single generic design effect can miss differences between domains or estimators. [survey design documentation](https://r-survey.r-forge.r-project.org/pkgdown/docs/reference/svydesign.html)

## Monte Carlo Power for a Latent Association

This small teaching run fits a two-factor CFA of continuous indicators by ML. Factor variances are one in both population and analysis models. The prespecified two-sided Wald test targets the factor association. Loadings are 0.8, residual variances are 0.36, and the crossed null and alternative apply to that single parameter. Use a pilot before any larger grid and inspect warnings as well as convergence, admissibility and finite tests. [lavaan simulation documentation](https://search.r-project.org/CRAN/refmans/lavaan/html/simulateData.html), [Wolf et al. (2013)](https://pmc.ncbi.nlm.nih.gov/articles/PMC4334479/)

```r
set.seed(4751)
analysis_model <- '
  reading =~ read1 + read2 + read3
  writing =~ write1 + write2 + write3
  reading ~~ writing
'
population_model <- '
  reading =~ 0.8*read1 + 0.8*read2 + 0.8*read3
  writing =~ 0.8*write1 + 0.8*write2 + 0.8*write3
  reading ~~ 1*reading
  writing ~~ 1*writing
  reading ~~ %g*writing
  read1 ~~ 0.36*read1
  read2 ~~ 0.36*read2
  read3 ~~ 0.36*read3
  write1 ~~ 0.36*write1
  write2 ~~ 0.36*write2
  write3 ~~ 0.36*write3
'

one_attempt <- function(n, association) {
  data <- lavaan::simulateData(
    sprintf(population_model, association),
    sample.nobs = n
  )
  fit <- lavaan::cfa(analysis_model, data = data, std.lv = TRUE)
  if (!lavaan::lavInspect(fit, "converged")) {
    return(data.frame(status = "nonconverged", p_value = NA_real_))
  }
  if (!lavaan::lavInspect(fit, "post.check")) {
    return(data.frame(status = "inadmissible", p_value = NA_real_))
  }
  parameters <- lavaan::parameterEstimates(fit)
  target <- subset(parameters, lhs == "reading" & op == "~~" & rhs == "writing")
  stopifnot(nrow(target) == 1L)
  if (!is.finite(target$se) || target$se <= 0 || !is.finite(target$pvalue)) {
    return(data.frame(status = "no_test", p_value = NA_real_))
  }
  data.frame(status = "usable", p_value = target$pvalue)
}

conditions <- expand.grid(n = c(150, 300), association = c(0, 0.3))
attempts_per_cell <- 30
results <- do.call(
  rbind,
  lapply(seq_len(nrow(conditions)), function(cell) {
    condition <- conditions[cell, ]
    attempts <- do.call(
      rbind,
      replicate(
        attempts_per_cell,
        one_attempt(condition$n, condition$association),
        simplify = FALSE
      )
    )
    data.frame(
      n = condition$n,
      association = condition$association,
      attempt = seq_len(attempts_per_cell),
      attempts
    )
  })
)

alpha <- 0.05
summarize_cell <- function(cell) {
  n_attempted <- nrow(cell)
  usable <- cell$status == "usable"
  n_usable <- sum(usable)
  n_rejected <- sum(cell$p_value[usable] < alpha)
  joint_rate <- n_rejected / n_attempted
  mc_interval <- binom.test(n_rejected, n_attempted)$conf.int
  data.frame(
    n = cell$n[1],
    association = cell$association[1],
    n_attempted,
    n_usable,
    n_rejected,
    conditional_rate = if (n_usable > 0) n_rejected / n_usable else NA_real_,
    joint_rate,
    mc_lower = mc_interval[1],
    mc_upper = mc_interval[2]
  )
}
cells <- split(results, list(results$n, results$association))
summary_table <- do.call(rbind, lapply(cells, summarize_cell))
with(results, table(n, association, status))
summary_table
```

Interpret the null and alternative rows as false-positive and detection probabilities under their respective scenarios. The joint rate includes all attempts and measures obtaining a usable rejection. The conditional rate describes rejection among usable fits. The binomial intervals show Monte Carlo uncertainty for the joint rate under independent replications, including at the boundaries. Thirty attempts per cell illustrate the workflow. For an actual decision, choose replication counts from a precision target, examine the failure pattern, evaluate fit/estimator choices under realistic scenarios, and include bias or interval coverage if they drive the sample-size decision. Extend the condition grid before selecting a design if its decision is sensitive to uncertain effects, loadings, missingness, group imbalance or clustering. [Morris, White and Crowther (2019)](https://doi.org/10.1002/sim.8086)

A missing target row or unexpected fitting error stops this pilot for diagnosis. Use the [failure-handling guidance](../../r-simulation-execution-and-evaluation/references/failures-and-performance.md) before extending it to a design with recognized method exceptions or a partially completed run.

For precision of the latent association, extract the planned interval limits, retain unavailable intervals, and calculate coverage against the population value and the probability of meeting the prespecified width. For an analytical SEM calculation, verify that the discrepancy and comparison models represent the intended null and alternative. An analytical likelihood-ratio comparison and the example Wald test need separate checks. [semPower manual](https://moshagen.github.io/semPower/)
