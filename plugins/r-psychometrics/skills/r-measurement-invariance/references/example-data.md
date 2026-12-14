# Synthetic inputs for the invariance examples

Run this setup for either worked example. The two complete groups have the same item parameters and different latent means and variances. The `*_shifted` copies introduce a known change in group B's fifth item. The continuous change is an intercept shift. The ordinal change moves only the middle threshold and leaves two threshold anchors for that item. Four ordered categories occur in each group.

```r
library(dplyr)

set.seed(20261212)
n <- 1800L
group <- rep(c("A", "B"), each = n)
eta <- c(rnorm(n), rnorm(n, mean = .45, sd = 1.15))
loadings <- c(.80, .72, .68, .77, .70)
errors <- matrix(rnorm(length(eta) * length(loadings)), nrow = length(eta))
response <- tcrossprod(eta, loadings) + errors

colnames(response) <- paste0("y", 1:5)
continuous <- tibble::as_tibble(response) |>
  mutate(group = group)
continuous_shifted <- continuous |>
  mutate(y5 = y5 + .80 * (group == "B"))

cuts <- c(-Inf, -.90, 0, .90, Inf)
ordinal <- continuous |>
  mutate(across(y1:y5, ~ cut(.x, cuts, labels = FALSE)))

shifted_cuts <- c(-Inf, -.90, .60, .90, Inf)
ordinal_shifted <- ordinal |>
  mutate(
    y5 = if_else(
      group == "B",
      cut(continuous$y5, shifted_cuts, labels = FALSE),
      y5
    )
  )
```
