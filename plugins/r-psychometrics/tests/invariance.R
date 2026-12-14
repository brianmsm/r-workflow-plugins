# Replay the published examples on their synthetic fixtures.
# Run from the repository root with Rscript --vanilla plugins/r-psychometrics/tests/invariance.R
options(warn = 2)
source("plugins/r-psychometrics/tests/reference-code.R")

references <- "plugins/r-psychometrics/skills/r-measurement-invariance/references"

replay <- function(file, where, section = NULL) {
  code <- reference_code(file.path(references, file), section)
  invisible(capture.output(result <- eval(parse(text = code), envir = where)))
  invisible(result)
}

check_sample <- function(fits) {
  groups <- lavInspect(fits[[1]], "group.label")
  cases <- lavInspect(fits[[1]], "case.idx")
  sample_statistics <- lavInspect(fits[[1]], "sampstat")
  for (fit in fits) {
    table <- parTable(fit)
    stopifnot(
      lavInspect(fit, "converged"), lavInspect(fit, "post.check"),
      all(is.finite(table$se[table$free > 0])),
      identical(groups, c("A", "B")),
      identical(lavInspect(fit, "group.label"), groups),
      identical(lavInspect(fit, "case.idx"), cases),
      identical(lavInspect(fit, "sampstat"), sample_statistics),
      identical(unname(lengths(cases)), c(1800L, 1800L))
    )
  }
}

check_difference <- function(result, fits, df, method) {
  steps <- result[is.finite(result[["Df diff"]]), ]
  explicit <- do.call(lavTestLRT, c(fits, list(method = method)))
  naive <- diff(result$Chisq)
  p <- steps[["Pr(>Chisq)"]]
  stopifnot(
    isTRUE(all.equal(result[["Chisq diff"]], explicit[["Chisq diff"]])),
    identical(as.integer(steps[["Df diff"]]), df),
    all(is.finite(steps[["Chisq diff"]])),
    all(is.finite(p) & p >= 0 & p <= 1),
    max(abs(steps[["Chisq diff"]] - naive)) > 1e-4
  )
  print(result)
}

parameters <- function(fit, op, lhs) {
  rows <- parTable(fit)
  rows[rows$op == op & rows$lhs %in% lhs, ]
}

check_equal <- function(rows, count, fixed = FALSE) {
  left <- rows[rows$group == 1, ]
  right <- rows[rows$group == 2, ]
  stopifnot(
    nrow(left) == count, nrow(right) == count,
    identical(left$lhs, right$lhs), identical(left$rhs, right$rhs),
    all(nzchar(left$label)), identical(left$label, right$label),
    all(abs(left$est - right$est) < 1e-7),
    all((rows$free == 0) == fixed)
  )
}

check_factor_scale <- function(fit, free_mean, free_variance) {
  means <- parameters(fit, "~1", "F")
  vars <- parameters(fit, "~~", "F")
  stopifnot(
    identical(means$free > 0, c(FALSE, free_mean)),
    identical(vars$free > 0, c(FALSE, free_variance)),
    means$est[1] == 0, vars$est[1] == 1
  )
  if (free_mean) {
    stopifnot(abs(means$est[2] - .45) < .12, means$se[2] > 0)
  }
  if (free_variance) {
    stopifnot(abs(vars$est[2] - 1.15^2) < .20)
  }
}

full <- new.env()
replay("example-data.md", full)
replay("continuous.md", full, "Full invariance sequence")
mlr <- replay("continuous.md", full, "Residual invariance and comparisons")
replay("ordinal.md", full, "Four-category sequence")
wlsmv <- replay("ordinal.md", full, "Loadings, intercepts and residuals")

items <- paste0("y", 1:5)
with(full, {
  continuous_fits <- list(configural, metric, scalar, strict)
  ordinal_fits <- list(ord_configural, ord_thresholds, ord_metric, ord_scalar, ord_strict)
  check_sample(continuous_fits)
  check_sample(ordinal_fits)
  check_difference(mlr, continuous_fits, c(4L, 4L, 5L), "satorra.bentler.2001")
  check_difference(wlsmv, ordinal_fits, c(5L, 4L, 4L, 5L), "satorra.2000")
  check_equal(parameters(metric, "=~", "F"), 5L)
  check_equal(parameters(scalar, "~1", items), 5L)
  check_equal(parameters(strict, "~~", items), 5L)
  check_factor_scale(configural, free_mean = FALSE, free_variance = FALSE)
  check_factor_scale(metric, free_mean = FALSE, free_variance = TRUE)
  check_factor_scale(scalar, free_mean = TRUE, free_variance = TRUE)

  thresholds <- parameters(ord_configural, "|", items)
  stopifnot(nrow(thresholds) == 30L, length(unique(thresholds$label)) == 30L)
  check_equal(parameters(ord_thresholds, "|", items), 15L)
  for (op in c("~1", "~~")) {
    base <- parameters(ord_configural, op, items)
    threshold_model <- parameters(ord_thresholds, op, items)
    stopifnot(all(base$free == 0), all((threshold_model$free > 0) ==
                                        (threshold_model$group == 2)))
  }
  check_equal(parameters(ord_metric, "=~", "F"), 5L)
  check_equal(parameters(ord_scalar, "~1", items), 5L, fixed = TRUE)
  check_equal(parameters(ord_strict, "~~", items), 5L, fixed = TRUE)
  check_factor_scale(ord_configural, free_mean = FALSE, free_variance = FALSE)
  check_factor_scale(ord_metric, free_mean = FALSE, free_variance = TRUE)
  check_factor_scale(ord_scalar, free_mean = TRUE, free_variance = TRUE)
})

constraint_view <- replay("diagnostics.md", full, "Check inputs and constraints")
stopifnot(sum(constraint_view$op == "|" & constraint_view$lhs == "y5") == 6L)

shifted <- new.env()
shifted$continuous <- shifted$continuous_shifted <- full$continuous_shifted
shifted$ordinal <- shifted$ordinal_shifted <- full$ordinal_shifted
replay("continuous.md", shifted, "Full invariance sequence")
mlr_partial <- replay("continuous.md", shifted, "Partial intercept invariance")
replay("ordinal.md", shifted, "Four-category sequence")
wlsmv_partial <- replay("ordinal.md", shifted, "Partial threshold invariance")

with(shifted, {
  check_sample(list(configural, metric, partial_scalar, scalar))
  check_sample(list(ord_configural, ord_partial_thresholds, ord_thresholds))
  check_difference(mlr_partial, list(metric, partial_scalar, scalar), c(3L, 1L), "satorra.bentler.2001")
  check_difference(wlsmv_partial, list(ord_configural, ord_partial_thresholds, ord_thresholds),
                   c(4L, 1L), "satorra.2000")
  check_equal(parameters(partial_scalar, "=~", "F"), 5L)
  check_equal(parameters(partial_scalar, "~1", items[1:4]), 4L)
  released_intercept <- parameters(partial_scalar, "~1", "y5")
  stopifnot(all(released_intercept$free > 0),
            all(!nzchar(released_intercept$label)),
            abs(diff(released_intercept$est) - .80) < .12)
  check_factor_scale(partial_scalar, free_mean = TRUE, free_variance = TRUE)

  thresholds <- parameters(ord_partial_thresholds, "|", items)
  released <- thresholds$lhs == "y5" & thresholds$rhs == "t2"
  check_equal(thresholds[!released, ], 14L)
  stopifnot(all(thresholds$free[released] > 0),
            length(unique(thresholds$label[released])) == 2L,
            abs(diff(thresholds$est[released]) - .60) < .15)
  obs_var <- parameters(ord_partial_thresholds, "~~", "y5")
  stopifnot(identical(obs_var$free > 0, c(FALSE, TRUE)))
})
stopifnot(mlr_partial["scalar", "Pr(>Chisq)"] < 1e-6,
          wlsmv_partial["ord_thresholds", "Pr(>Chisq)"] < 1e-6)

# Three categories consume both threshold restrictions as identification.
ternary <- new.env()
ternary$ordinal <- full$ordinal
ternary$ordinal[items] <- lapply(ternary$ordinal[items], pmin, 3L)
replay("ordinal.md", ternary, "Four-category sequence")
check_sample(list(ternary$ord_configural, ternary$ord_thresholds))
check_equal(parameters(ternary$ord_thresholds, "|", items), 10L)
stopifnot(
  abs(diff(sapply(list(ternary$ord_configural, ternary$ord_thresholds),
                  fitMeasures, "df"))) < 1e-7,
  abs(diff(sapply(list(ternary$ord_configural, ternary$ord_thresholds),
                  fitMeasures, "chisq"))) < 1e-6
)

cat("\nMeasurement invariance checks passed with lavaan",
    as.character(packageVersion("lavaan")), "and semTools",
    as.character(packageVersion("semTools")), "\n")
