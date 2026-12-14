# Worked Generators

Each example can run on its own. The first and third use base R. The moment example requires MASS.

## Mixed-Type Teaching Data

The exercise estimates a group difference and a slope from a complete continuous outcome. Equal allocation is part of the exercise. The group difference of 6 and slope of 0.4 are population quantities. The age generator has a shared distribution across groups. The optional follow-up field illustrates missingness related to observed baseline information.

```r
set.seed(4721)
n_per_group <- 120
group <- factor(rep(c("comparison", "program"), each = n_per_group))
age <- sample(20:65, size = length(group), replace = TRUE)
program <- as.integer(group == "program")
score <- 48 + 6 * program + 0.4 * (age - 40) + rnorm(length(group), sd = 7)

follow_up <- score + rnorm(length(group), sd = 3)
missing_probability <- plogis(-2 + 0.05 * (40 - age))
follow_up[runif(length(group)) < missing_probability] <- NA_real_

class_data <- tibble::tibble(
  id = seq_along(group),
  group,
  age,
  score,
  follow_up
)
table(class_data$group)
with(class_data, table(group, is.na(follow_up)))
summary(lm(score ~ group + age, data = class_data))
```

Check keys, observed ranges, group sizes, realized missingness, and the estimates learners will see. Missingness is generated from observed age. An analysis of follow-up would need its own missingness method. For an exercise about repeated visits, sample people once, generate person-specific effects, and create visit rows using the same person identifier. Derive conditional effects directly from the equation when introducing moderation. For a mediator, generate it before the outcome and record the component paths before inspecting the realized indirect effect.

## Random Versus Exact Moments

The matrix below specifies continuous measurements with covariance 3 and correlation 0.5. The ordinary draw has random sample moments. The constrained sample illustrates a prescribed covariance matrix. Use more rows than variables for full-rank exact sample covariance. Check symmetry, units and positive definiteness when changing the matrix. [MASS documentation](https://stat.ethz.ch/R-manual/R-patched/library/MASS/html/mvrnorm.html)

```r
set.seed(4722)
target_mean <- c(baseline = 12, follow_up = 15)
target_covariance <- matrix(c(4, 3, 3, 9), nrow = 2)

random_sample <- MASS::mvrnorm(80, target_mean, target_covariance)
constrained_sample <- MASS::mvrnorm(
  80,
  target_mean,
  target_covariance,
  empirical = TRUE
)
colMeans(random_sample)
cov(random_sample)
colMeans(constrained_sample)
cov(constrained_sample)
```

Exact sample moments condition the generated rows jointly and remove the usual sampling variability in those moments. Use unconstrained draws for power, interval coverage and method evaluation. Check again after any changes such as rounding or restricting the range.

## Continuous and Ordinal Indicators From One Factor

Let a standard-normal factor drive three underlying continuous responses. With independent residuals, the variance of each response is one and its correlation with another response is the product of their loadings. Fixed thresholds give four categories with varying frequencies. The thresholds apply to latent responses, so the resulting observed category counts and score correlations vary.

```r
set.seed(4723)
n <- 400
loadings <- c(item_1 = 0.8, item_2 = 0.7, item_3 = 0.6)
factor_score <- rnorm(n)
errors <- sapply(loadings, function(loading) {
  rnorm(n, sd = sqrt(1 - loading^2))
})
responses <- tcrossprod(factor_score, loadings) + errors

thresholds <- c(-Inf, -1, 0.15, 0.9, Inf)
items <- as.data.frame(lapply(as.data.frame(responses), function(response) {
  cut(response, breaks = thresholds, ordered_result = TRUE)
}))
lapply(items, table)
cor(responses)
```

Inspect cell counts overall and by group, level order and identification before fitting the planned ordinal model. A category can be sparse or absent in a generated sample even when its population probability is positive. For additional factors, group differences, or structural paths, specify the population model explicitly. `lavaan::simulateData()` provides a native route when the supplied syntax implements the intended DGP. Check generated moments or category frequencies and the distinction between population and analysis syntax. [lavaan documentation](https://search.r-project.org/CRAN/refmans/lavaan/html/simulateData.html)
