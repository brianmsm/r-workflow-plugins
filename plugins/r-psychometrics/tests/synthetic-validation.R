# Synthetic checks for the documented r-psychometrics slice.
# Run from the repository root:
# Rscript --vanilla plugins/r-psychometrics/tests/synthetic-validation.R plugins/r-psychometrics
# Assertions/helpers are verification mechanics, not user-analysis scaffolding.

args <- commandArgs(trailingOnly = TRUE)
plugin_root <- if (length(args)) args[[1]] else "plugins/r-psychometrics"
source(file.path(plugin_root, "tests/reference-code.R"))

# Execute the actual documented R blocks, not a separately maintained recipe.
run_reference <- function(relative_path, example = NULL) {
  path <- file.path(plugin_root, relative_path)
  setup_path <- file.path(dirname(path), "example-data.md")
  setup <- lapply(example, function(section) reference_code(setup_path, section))
  code <- c(unlist(setup, use.names = FALSE), reference_code(path))
  result <- new.env(parent = globalenv())
  # Collect direct console results without requiring assignments in the examples.
  displays <- list()
  for (expr in parse(text = code)) {
    value <- withVisible(eval(expr, envir = result))
    if (value$visible && is.call(expr)) {
      fun <- deparse1(expr[[1L]])
      displays[[fun]] <- c(displays[[fun]], list(value$value))
    }
  }
  result$.displays <- displays
  result
}

expect_near <- function(actual, expected, label, tolerance = 1e-8) {
  if (!isTRUE(all.equal(as.numeric(actual), as.numeric(expected),
                       tolerance = tolerance, check.attributes = FALSE))) {
    stop(label, ": numerical mismatch")
  }
  cat("PASS:", label, "\n")
}

# Known single-group parameter identity; no general-purpose extractor.
check_estimates <- function(fit, reported, metric = FALSE, ci = 0.95) {
  native <- if (identical(metric, FALSE)) {
    lavaan::parameterEstimates(fit, ci = TRUE, level = ci)
  } else {
    lavaan::standardizedSolution(
      fit, type = if (identical(metric, TRUE)) "std.all" else metric,
      ci = TRUE, level = ci
    )
  }
  reported <- as.data.frame(reported)
  native_key <- paste(native$lhs, native$op, native$rhs, sep = "\r")
  report_key <- paste(reported$To, reported$Operator, reported$From, sep = "\r")
  stopifnot(!anyDuplicated(native_key), !anyDuplicated(report_key),
            nrow(native) == nrow(reported))
  ix <- match(report_key, native_key)
  stopifnot(!anyNA(ix))
  native_estimate <- if (identical(metric, FALSE)) "est" else "est.std"
  report_fields <- c("Coefficient", "SE", "CI_low", "CI_high", "z", "p")
  native_fields <- c(native_estimate, "se", "ci.lower", "ci.upper", "z", "pvalue")
  expect_near(as.matrix(reported[, report_fields]),
       as.matrix(native[ix, native_fields]),
       paste("parameter/SE/CI/z/p equivalence:", metric))
}

check_fit <- function(fit, reported, family) {
  index_suffix <- switch(family, standard = "", scaled = ".scaled", robust = ".robust")
  test_suffix <- if (family == "standard") "" else ".scaled"
  native_names <- c(
    paste0(c("chisq", "df", "pvalue"), test_suffix),
    paste0(c("cfi", "tli", "rmsea", "rmsea.ci.lower", "rmsea.ci.upper"), index_suffix),
    "srmr"
  )
  report_names <- c("Chi2", "Chi2_df", "p_Chi2", "CFI", "TLI", "RMSEA",
                    "RMSEA_CI_low", "RMSEA_CI_high", "SRMR")
  reported <- as.data.frame(reported)
  stopifnot(nrow(reported) == 1L, all(report_names %in% names(reported)))
  native <- lavaan::fitMeasures(fit, native_names)
  stopifnot(identical(names(native), native_names))
  expect_near(unlist(reported[1, report_names]), native,
       paste("fit-family equivalence:", family))
  expect_near(reported$NOBS, sum(lavaan::lavInspect(fit, "nobs")), "reported sample size")
}

check_comparison <- function(fit1, fit2, fit_table, estimate_table, family) {
  fit_table <- as.data.frame(fit_table)
  stopifnot(identical(as.character(fit_table$MODEL), c("independent", "residual")))
  check_fit(fit1, fit_table[fit_table$MODEL == "independent", ], family)
  check_fit(fit2, fit_table[fit_table$MODEL == "residual", ], family)
  estimate_table <- as.data.frame(estimate_table)
  for (label in c("independent", "residual")) {
    fit <- if (label == "independent") fit1 else fit2
    present <- !is.na(estimate_table[[paste0("Coefficient.", label)]])
    columns <- paste0(c("Coefficient", "SE", "CI_low", "CI_high", "z", "p"), ".", label)
    one <- estimate_table[present, c("To", "Operator", "From", columns)]
    names(one)[4:9] <- c("Coefficient", "SE", "CI_low", "CI_high", "z", "p")
    check_estimates(fit, one, "std.all")
  }
  cat("PASS: comparison parameter alignment and fit preservation\n")
}

# Item key, denominators, alpha and item-rest correlations ----
previous_cores <- getOption("mc.cores")
item <- run_reference("skills/r-item-and-reliability-analysis/references/items-and-consistency.md",
  example = "Raw item responses")
stopifnot(identical(getOption("mc.cores"), previous_cores),
          identical(is.na(item$scores$total), item$scores$n_answered < 6L),
          item$score_counts$n_respondents == 480L,
          item$score_counts$n_scored == 429L,
          is.na(item$scores$total[51]),
          all(item$item_counts$n_total == 480L))
expect_near(item$items_scored$q3, 6 - item$items_raw$q3, "declared q3 key")
expect_near(item$items_scored$q6, 6 - item$items_raw$q6, "declared q6 key")
S <- stats::cov(item$items_complete)
R <- stats::cor(item$items_complete)
k <- ncol(S)
alpha_formula <- k / (k - 1) * (1 - sum(diag(S)) / sum(S))
alpha_standardized_formula <- k / (k - 1) * (1 - k / sum(R))
expect_near(item$alpha_fit$total$raw_alpha, alpha_formula, "raw alpha covariance formula")
expect_near(item$alpha_fit$total$std.alpha, alpha_standardized_formula, "standardized alpha formula")
rest <- vapply(seq_len(k), function(j) {
  stats::cor(item$items_complete[[j]], rowSums(item$items_complete[, -j]))
}, numeric(1))
expect_near(item$alpha_fit$item.stats$r.drop, rest, "item-rest correlations")
stopifnot(nrow(item$alpha_fit$boot) == 200L,
          all(is.finite(item$alpha_fit$boot.ci)))
expect_near(item$alpha_fit$boot.ci[c(1, 3)],
     stats::quantile(item$alpha_fit$boot[, "raw_alpha"], c(0.025, 0.975)),
     "native raw-alpha bootstrap percentile endpoints")
cat("EVIDENCE alpha =", format(alpha_formula, digits = 10),
    "; scored N =", item$score_counts$n_scored, "\n")

# The fourth item varies only among respondents excluded from the coefficient.
keyed <- data.frame(
  q1 = c(1, 2, 3, 4, 5, 2, 4, 5),
  q2 = c(1, 3, 2, 4, 4, 2, 5, 5),
  q3 = c(2, 1, 3, 3, 5, 2, NA, NA),
  q4 = c(3, 3, 3, 3, 3, 3, 1, 5)
)
eligible <- keyed[complete.cases(keyed), ]
stopifnot(var(keyed$q4) > 0, var(eligible$q4) == 0)
raw_coefficient <- function(x) {
  k <- ncol(x)
  k / (k - 1) * (1 - sum(diag(cov(x))) / var(rowSums(x)))
}

# Exercise the documented point estimate, including a rare response and a
# negative association that does not authorize changing the declared key.
point_code <- parse(text = reference_code(file.path(
  plugin_root, "skills/r-item-and-reliability-analysis/SKILL.md"
)))
rare <- item$items_complete
rare$q6 <- 4L
rare$q6[which.max(rare$q1)] <- 5L
negative <- item$items_complete
negative$q3 <- 6L - negative$q3
for (inputs in list(item$items_complete, rare, negative)) {
  example <- list2env(list(items_complete = inputs))
  suppressWarnings(eval(point_code, example))
  stopifnot(identical(rownames(example$alpha_fit$item.stats), names(inputs)))
  expect_near(example$alpha_fit$total$raw_alpha, raw_coefficient(inputs),
              "point example preserves the supplied directions and item set")
}

# The constant case is outside the point example's preconditions.
warnings_seen <- character()
reduced <- withCallingHandlers(psych::alpha(eligible), warning = function(w) {
  warnings_seen <<- c(warnings_seen, conditionMessage(w))
  invokeRestart("muffleWarning")
})
stopifnot(any(grepl("q4", warnings_seen)),
          identical(rownames(reduced$item.stats), names(eligible)[1:3]))
expect_near(reduced$scores, rowMeans(eligible), "default scores retain the constant")
expect_near(reduced$total$raw_alpha, raw_coefficient(eligible[1:3]),
            "automatic deletion changes the item set")
stopifnot(!isTRUE(all.equal(reduced$total$raw_alpha, raw_coefficient(eligible))))
# A version that supports constant items must still use all four items.
fixed <- tryCatch(
  suppressWarnings(psych::alpha(eligible, delete = FALSE)),
  error = identity
)
if (inherits(fixed, "error")) {
  stopifnot(grepl("correlation matrix|constant|variance", conditionMessage(fixed),
                  ignore.case = TRUE))
} else {
  expect_near(fixed$total$raw_alpha, raw_coefficient(eligible),
              "fixed key with a constant item")
}

check_overviews <- function(views, indices = c("cfi.scaled", "cfi.scaled")) {
  stopifnot(length(views) == length(indices))
  for (i in seq_along(views)) {
    stopifnot("std.all" %in% names(views[[i]]$pe), indices[i] %in% names(views[[i]]$fit))
  }
}

# CFA-based reliability and native covariance denominators ----
rel <- run_reference("skills/r-item-and-reliability-analysis/references/model-based-reliability.md",
  example = "Congeneric indicators")
check_overviews(rel$.displays$summary, c("cfi", "cfi.scaled"))
coefficients <- rel$.displays[["semTools::compRelSEM"]]
stopifnot(length(coefficients) == 4L,
          all(lengths(coefficients) == 1L),
          all(is.finite(unlist(coefficients))))
stopifnot(lavaan::lavInspect(rel$fit_reliability_continuous, "post.check"),
          lavaan::lavInspect(rel$fit_reliability_ordinal, "post.check"))
mat <- lavaan::lavInspect(rel$fit_reliability_continuous, "est")
common <- mat$lambda %*% mat$psi %*% t(mat$lambda)
expect_near(unlist(coefficients[[1]]),
     sum(common) / sum(lavaan::lavInspect(rel$fit_reliability_continuous, "sampstat")$cov),
     "continuous reliability, observed denominator")
expect_near(unlist(coefficients[[2]]),
     sum(common) / sum(common + mat$theta),
     "continuous reliability, model-implied denominator")
mat_ord <- lavaan::lavInspect(rel$fit_reliability_ordinal, "est")
common_ord <- mat_ord$lambda %*% mat_ord$psi %*% t(mat_ord$lambda)
expect_near(unlist(coefficients[[4]]),
     sum(common_ord) / sum(lavaan::lavInspect(rel$fit_reliability_ordinal, "sampstat")$cov),
     "ordinal latent-response reliability formula")
ordinal_score_reliability <- as.numeric(unlist(coefficients[[3]]))
latent_response_reliability <- as.numeric(unlist(coefficients[[4]]))
stopifnot(is.finite(ordinal_score_reliability),
          ordinal_score_reliability > 0, ordinal_score_reliability < 1,
          abs(ordinal_score_reliability - latent_response_reliability) > 0.005)
cat("EVIDENCE ordinal score reliability =", ordinal_score_reliability,
    "; latent-response reliability =", latent_response_reliability, "\n")

# Continuous EFA: rotation-invariant covariance and structure relationships ----
efa <- run_reference("skills/r-exploratory-factor-analysis/references/retention-and-psych.md",
  example = "Continuous indicators")
pattern <- unclass(stats::loadings(efa$efa_two))
factor_cov <- efa$efa_two$Phi
common_efa <- pattern %*% factor_cov %*% t(pattern)
expect_near(efa$efa_two$Structure, pattern %*% factor_cov, "oblique pattern to structure")
expect_near(efa$efa_two$communality, diag(common_efa), "oblique communalities")
expect_near(efa$efa_two$uniquenesses, 1 - diag(common_efa), "EFA uniquenesses")
expect_near(efa$efa_two$residual, stats::cor(efa$efa_items) - common_efa,
     "psych native residual matrix, including diagonal uniquenesses")
stopifnot(efa$efa_two$dof == 13L, all(efa$efa_two$uniquenesses > 0),
          efa$parallel_fit$nfact == 2L)
cat("EVIDENCE continuous parallel-analysis suggestion =", efa$parallel_fit$nfact, "\n")

# Ordinal EFA: return classes, estimator/inference and native representation ----
efa_ord <- run_reference("skills/r-exploratory-factor-analysis/references/ordinal-lavaan.md",
  example = "Ordinal indicators")
stopifnot(inherits(efa_ord$efa_one, "lavaan"),
          inherits(efa_ord$efa_ordinal, "lavaan"),
          lavaan::lavInspect(efa_ord$efa_ordinal, "converged"),
          lavaan::lavInspect(efa_ord$efa_ordinal, "post.check"))
opt <- lavaan::lavInspect(efa_ord$efa_ordinal, "options")
stopifnot(opt$estimator == "DWLS", "scaled.shifted" %in% opt$test,
          grepl("robust", opt$se))
set.seed(20323)
overview <- lavaan::efa(
  data = efa_ord$ordinal_items, nfactors = 1:2,
  ordered = TRUE, rotation = list("oblimin", rstarts = 30)
)
stopifnot(inherits(overview, "efaList"))
overview_metrics <- lavaan::fitMeasures(
  overview, c("chisq.scaled", "cfi.scaled", "rmsea.scaled")
)
expect_near(overview_metrics[, "nfactors = 1"],
     lavaan::fitMeasures(efa_ord$efa_one, rownames(overview_metrics)),
     "EFA list and standalone one-factor scaled fit", tolerance = 1e-6)
expect_near(overview_metrics[, "nfactors = 2"],
     lavaan::fitMeasures(efa_ord$efa_ordinal, rownames(overview_metrics)),
     "EFA list and standalone two-factor scaled fit", tolerance = 1e-6)
set.seed(20323)
efa_ordinal_refit <- lavaan::efa(
  data = efa_ord$ordinal_items, nfactors = 2,
  ordered = TRUE, estimator = "WLSMV",
  rotation = list("oblimin", orthogonal = FALSE, rstarts = 30),
  bounds = "pos.var", missing = "listwise", output = "lavaan"
)
expect_near(lavaan::lavInspect(efa_ord$efa_ordinal, "implied")$cov,
     lavaan::lavInspect(efa_ordinal_refit, "implied")$cov,
     "EFA return forms implied covariance", tolerance = 1e-6)
ordinal_summary <- summary(efa_ord$efa_ordinal, fit.measures = TRUE, standardized = TRUE)
stopifnot(inherits(ordinal_summary, "lavaan.summary"),
          length(ordinal_summary$fit) > 0L, nrow(ordinal_summary$pe) > 0L)
cat("PASS: native lavaan summary dispatch with fit and parameter content\n")
cat("EVIDENCE ordinal EFA scaled fit\n")
print(overview_metrics)

# Continuous MLR/FIML CFA and all four psymetrics operations ----
cont <- run_reference(
  "skills/r-cfa-sem/references/continuous-cfa.md",
  example = c("Two-domain CFA population", "Continuous CFA indicators")
)
check_overviews(cont$.displays$summary)
continuous_comparison <- cont$.displays[["psymetrics::compare_model_fit"]][[1]]
continuous_estimates <- cont$.displays[["psymetrics::compare_model_estimates"]][[1]]
continuous_difference <- cont$.displays$lavTestLRT[[1]]
stopifnot(lavaan::lavInspect(cont$fit_continuous, "converged"),
          lavaan::lavInspect(cont$fit_continuous, "post.check"),
          lavaan::lavInspect(cont$fit_continuous_residual, "post.check"),
          lavaan::lavInspect(cont$fit_continuous, "nobs") == 700L)
check_fit(cont$fit_continuous, psymetrics::model_fit(cont$fit_continuous), "scaled")
continuous_raw <- psymetrics::model_estimates(cont$fit_continuous)
check_estimates(cont$fit_continuous, continuous_raw)
check_estimates(cont$fit_continuous,
                psymetrics::model_estimates(cont$fit_continuous, standardized = "std.all"),
                "std.all")
check_comparison(cont$fit_continuous, cont$fit_continuous_residual,
                 continuous_comparison, continuous_estimates, "scaled")
for (metric in c("std.lv", "std.nox")) {
  check_estimates(
    cont$fit_continuous,
    psymetrics::model_estimates(cont$fit_continuous, standardized = metric, ci = 0.90),
    metric, ci = 0.90
  )
}
check_estimates(cont$fit_continuous,
                psymetrics::model_estimates(cont$fit_continuous, standardized = TRUE), TRUE)
stopifnot(continuous_difference[2, "Df diff"] == 1,
          is.finite(continuous_difference[2, "Chisq diff"]),
          continuous_difference[2, "Chisq diff"] > 0)
continuous_explicit <- lavaan::lavTestLRT(
  cont$fit_continuous_residual, cont$fit_continuous,
  method = "satorra.bentler.2001"
)
expect_near(as.matrix(continuous_difference), as.matrix(continuous_explicit),
     "default MLR comparison matches Satorra-Bentler 2001")
cont_scaled <- lavaan::fitMeasures(cont$fit_continuous, "chisq.scaled")
cont_scaled_less <- lavaan::fitMeasures(cont$fit_continuous_residual, "chisq.scaled")
stopifnot(abs(continuous_difference[2, "Chisq diff"] -
              (cont_scaled - cont_scaled_less)) > 1e-3)
cat("PASS: adjusted MLR difference is not naive scaled subtraction\n")

# Ordinary ML and the same complete-data point-estimation target as MLR.
model_ml_check <- '
  domain_a =~ a1 + a2 + a3 + a4
  domain_b =~ b1 + b2 + b3 + b4
  a2 ~~ a4
'
fit_ml_check <- lavaan::cfa(
  model_ml_check, data = cont$continuous_complete, estimator = "ML",
  std.lv = FALSE, meanstructure = TRUE, missing = "listwise"
)
summary_ml <- summary(fit_ml_check, fit.measures = TRUE, standardized = TRUE)
stopifnot(inherits(summary_ml, "lavaan.summary"),
          lavaan::lavInspect(fit_ml_check, "post.check"))
check_fit(fit_ml_check, psymetrics::model_fit(fit_ml_check), "standard")
check_estimates(fit_ml_check, psymetrics::model_estimates(fit_ml_check))
fit_mlr_complete_check <- lavaan::cfa(
  model_ml_check, data = cont$continuous_complete, estimator = "MLR",
  std.lv = FALSE, meanstructure = TRUE, missing = "listwise"
)
expect_near(lavaan::coef(fit_ml_check), lavaan::coef(fit_mlr_complete_check),
     "ML and MLR point estimates on identical complete data")

# Ordinal CFA: exact scaled default, distinct optional alternatives and tables.
ord <- run_reference(
  "skills/r-cfa-sem/references/ordinal-cfa.md",
  example = c("Two-domain CFA population", "Ordered CFA indicators")
)
check_overviews(ord$.displays$summary)
ordinal_comparison <- ord$.displays[["psymetrics::compare_model_fit"]][[1]]
ordinal_estimates <- ord$.displays[["psymetrics::compare_model_estimates"]][[1]]
ordinal_difference <- ord$.displays$lavTestLRT[[1]]
stopifnot(lavaan::lavInspect(ord$fit_ordinal, "converged"),
          lavaan::lavInspect(ord$fit_ordinal, "post.check"),
          lavaan::lavInspect(ord$fit_ordinal_residual, "post.check"))
# Both comparisons inspect the same named pair, on the fitted response scale.
for (pair in list(
  list(cont, cont$fit_continuous, cont$fit_continuous_residual),
  list(ord, ord$fit_ordinal, ord$fit_ordinal_residual)
)) {
  shown <- unlist(pair[[1]]$.displays[["["]])
  # The table rounds retained pairs and may omit a near-zero residual.
  tab <- lavaan::lavResiduals(pair[[2]], output = "table")
  target <- tab$res[tab$name %in% c("a4~~a2", "a2~~a4")]
  expect_near(round(shown[1], 3), target, "named pair in the initial residual table")
  native <- vapply(pair[2:3], function(fit) {
    observed <- lavaan::lavInspect(fit, "sampstat")$cov
    implied <- fitted(fit)$cov
    # Bentler rescales both moments using the observed standard deviations.
    scale <- sqrt(observed["a2", "a2"] * observed["a4", "a4"])
    (observed - implied)["a2", "a4"] / scale
  }, numeric(1))
  expect_near(shown, native, "full precision Bentler residuals")
  stopifnot(abs(shown[2]) < abs(shown[1]))
}
joint <- crossprod(!is.na(cont$continuous_items)) / nrow(cont$continuous_items)
expect_near(lavaan::lavInspect(cont$fit_continuous, "coverage"), joint,
            "FIML pairwise coverage and input")
# The residual table covers all pairs in magnitude order for this fixture.
residual_pairs <- lavaan::lavResiduals(ord$fit_ordinal, output = "table")
stopifnot(nrow(residual_pairs) == choose(8, 2),
          !is.unsorted(-abs(residual_pairs$res)))

# Compact output for multiple factors preserves the score names and estimates.
omega <- semTools::compRelSEM(ord$fit_ordinal, simplify = -1)
stopifnot(identical(names(omega), c("domain_a", "domain_b")))
expect_near(omega, semTools::compRelSEM(ord$fit_ordinal),
            "compact multi-factor reliability")
check_fit(ord$fit_ordinal, psymetrics::model_fit(ord$fit_ordinal), "scaled")
for (family in c("standard", "scaled", "robust")) {
  check_fit(ord$fit_ordinal,
            psymetrics::model_fit(ord$fit_ordinal, type = family, verbose = FALSE),
            family)
}
check_estimates(ord$fit_ordinal, psymetrics::model_estimates(ord$fit_ordinal))
check_estimates(ord$fit_ordinal,
                psymetrics::model_estimates(ord$fit_ordinal, standardized = "std.all"),
                "std.all")
check_comparison(ord$fit_ordinal, ord$fit_ordinal_residual,
                 ordinal_comparison, ordinal_estimates, "scaled")
compare_ord_explicit <- psymetrics::compare_model_fit(
  independent = ord$fit_ordinal, residual = ord$fit_ordinal_residual, type = "scaled"
)
expect_near(compare_ord_explicit$CFI, ordinal_comparison$CFI,
     "comparison default preserves explicit scaled CFI")
expect_near(compare_ord_explicit$RMSEA, ordinal_comparison$RMSEA,
     "comparison default preserves explicit scaled RMSEA")
families <- lavaan::fitMeasures(
  ord$fit_ordinal, c("cfi.scaled", "cfi.robust", "rmsea.scaled", "rmsea.robust")
)
stopifnot(abs(families["cfi.scaled"] - families["cfi.robust"]) > 1e-3,
          abs(families["rmsea.scaled"] - families["rmsea.robust"]) > 1e-3)
stopifnot(ordinal_difference[2, "Df diff"] == 1,
          ordinal_difference[2, "Chisq diff"] > 0)
ordinal_explicit <- lavaan::lavTestLRT(
  ord$fit_ordinal_residual, ord$fit_ordinal, method = "satorra.2000"
)
expect_near(as.matrix(ordinal_difference), as.matrix(ordinal_explicit),
     "default WLSMV comparison matches Satorra 2000")
naive_ordinal_diff <- lavaan::fitMeasures(ord$fit_ordinal, "chisq.scaled") -
  lavaan::fitMeasures(ord$fit_ordinal_residual, "chisq.scaled")
stopifnot(abs(ordinal_difference[2, "Chisq diff"] - naive_ordinal_diff) > 1e-3)
cat("PASS: adjusted WLSMV difference is not naive scaled subtraction\n")
cat("EVIDENCE distinct WLSMV index families\n")
print(families)

# Known labeling issue: verify the numerical metric, not a package fix.
raw_table <- as.data.frame(continuous_raw)
cov_row <- raw_table$To == "domain_a" & raw_table$Operator == "~~" &
  raw_table$From == "domain_b"
stopifnot(sum(cov_row) == 1L)
native_covariance <- lavaan::lavInspect(cont$fit_continuous, "cov.lv")["domain_a", "domain_b"]
native_correlation <- lavaan::lavInspect(cont$fit_continuous, "cor.lv")["domain_a", "domain_b"]
expect_near(raw_table$Coefficient[cov_row], native_covariance,
     "raw covariance preserved despite issue 55 label")
stopifnot(abs(native_covariance - native_correlation) > 0.01)
cat("EVIDENCE issue 55 component =", raw_table$Component[cov_row],
    "; covariance =", native_covariance, "; correlation =", native_correlation, "\n")

# Basic SEM: native regression reference and a direct delta-method identity.
sem_case <- run_reference(
  "skills/r-cfa-sem/references/basic-sem.md",
  example = c("Observed-path data", "Latent SEM data")
)
check_estimates(sem_case$fit_path, psymetrics::model_estimates(sem_case$fit_path))
check_estimates(sem_case$fit_latent_path, psymetrics::model_estimates(sem_case$fit_latent_path))
check_estimates(sem_case$fit_latent_path,
                psymetrics::model_estimates(sem_case$fit_latent_path, standardized = "std.all"),
                "std.all")
check_fit(sem_case$fit_latent_path, psymetrics::model_fit(sem_case$fit_latent_path), "scaled")
path_native <- lavaan::parameterEstimates(sem_case$fit_path)
stopifnot(lavaan::lavInspect(sem_case$fit_latent_path, "post.check"),
          lavaan::fitMeasures(sem_case$fit_path, "df") == 0L)
path_coef <- lavaan::coef(sem_case$fit_path)
lm_a <- stats::lm(preparation ~ access, data = sem_case$practice_data)
lm_b <- stats::lm(score ~ preparation + access, data = sem_case$practice_data)
expect_near(path_coef["a"], stats::coef(lm_a)["access"], "path a versus native lm")
expect_near(path_coef[c("b", "direct")], stats::coef(lm_b)[c("preparation", "access")],
     "path b/direct versus native lm")
indirect <- path_native[path_native$lhs == "indirect" &
                                 path_native$op == ":=", ]
V <- lavaan::vcov(sem_case$fit_path)
a <- path_coef["a"]
b <- path_coef["b"]
delta_se <- sqrt(b^2 * V["a", "a"] + a^2 * V["b", "b"] + 2 * a * b * V["a", "b"])
expect_near(indirect$est, a * b, "defined indirect effect")
expect_near(indirect$se, delta_se, "indirect delta-method SE")
check_estimates(sem_case$fit_latent_path,
                psymetrics::model_estimates(sem_case$fit_latent_path, standardized = "std.nox"),
                "std.nox")
cat("EVIDENCE observed-path indirect =", indirect$est, "; delta SE =", indirect$se, "\n")

# Cross-check each route against separate regressions and the reduced-form total.
practice <- sem_case$practice_data
a1 <- unname(coef(lm(preparation ~ access, practice))["access"])
second <- coef(lm(practice ~ access + preparation, data = practice))
outcome <- coef(lm(score ~ access + preparation + practice, data = practice))
route_one <- a1 * unname(outcome["preparation"])
route_two <- unname(second["access"] * outcome["practice"])
route_both <- a1 * unname(second["preparation"] * outcome["practice"])
expected <- c(via_preparation = route_one, via_practice = route_two,
              via_both = route_both, indirect = route_one + route_two + route_both,
              total = unname(coef(lm(score ~ access, practice))["access"]),
              difference = route_one - route_two)
paths <- lavaan::parameterEstimates(sem_case$practice_fit)
derived <- paths[paths$op == ":=", ]
stopifnot(setequal(derived$lhs, names(expected)))
expect_near(derived$est, expected[derived$lhs], "multiple routes, total and contrast")
expect_near(indirect$est, route_one + route_both, "one-mediator indirect includes both preparation routes")
expect_near(path_coef["direct"], lavaan::coef(sem_case$practice_fit)["direct"] + route_two,
            "one-mediator direct includes the practice-only route")
expect_near(path_native$est[path_native$lhs == "total" &
                                     path_native$op == ":="],
            expected["total"], "same total in the one- and two-mediator models")
# Differentiate a1*b1 - a2*b2 in the same order as the covariance submatrix.
gradient <- c(a1 = unname(outcome["preparation"]), b1 = a1,
              a2 = -unname(outcome["practice"]), b2 = -unname(second["access"]))
V_routes <- lavaan::vcov(sem_case$practice_fit)[names(gradient), names(gradient)]
expect_near(derived$se[derived$lhs == "difference"],
            sqrt(drop(t(gradient) %*% V_routes %*% gradient)),
            "joint-covariance delta SE for a difference of indirect effects")

# Negative cases: deliberately invalid inputs/solutions are not reported as success.
fiml_error <- tryCatch(
  lavaan::cfa(ord$model_ordinal, data = ord$ordinal_cfa_items,
              ordered = names(ord$ordinal_cfa_items),
              estimator = "WLSMV", missing = "fiml"),
  error = identity
)
stopifnot(inherits(fiml_error, "error"))
cat("PASS: unsupported ordinal FIML fails natively\n")

# Positive-definite covariance input with an exact one-factor Heywood solution.
heywood_cov <- matrix(c(1, .8, .8, .8, 1, .5, .8, .5, 1), 3, 3)
dimnames(heywood_cov) <- list(c("z1", "z2", "z3"), c("z1", "z2", "z3"))
stopifnot(min(eigen(heywood_cov, symmetric = TRUE)$values) > 0)
fit_heywood <- suppressWarnings(lavaan::cfa(
  "trait =~ z1 + z2 + z3", sample.cov = heywood_cov, sample.nobs = 500,
  estimator = "ML", std.lv = TRUE
))
stopifnot(lavaan::lavInspect(fit_heywood, "converged"),
          !suppressWarnings(lavaan::lavInspect(fit_heywood, "post.check")),
          any(diag(lavaan::lavInspect(fit_heywood, "theta")) < 0))
heywood_report <- suppressWarnings(psymetrics::model_estimates(fit_heywood, verbose = FALSE))
stopifnot(all(heywood_report$converged),
          any(heywood_report$Coefficient[heywood_report$Operator == "~~" &
                                          heywood_report$To == heywood_report$From] < 0))
cat("PASS: converged reporting object can still be inadmissible\n")

fit_unfinished <- suppressWarnings(lavaan::cfa(
  cont$model_continuous, data = cont$continuous_complete,
  estimator = "ML", std.lv = FALSE, control = list(iter.max = 1)
))
stopifnot(!lavaan::lavInspect(fit_unfinished, "converged"))
cat("PASS: nonconvergence is visible before substantive reporting\n")

cat("\nExecuted package versions\n")
print(R.version.string)
print(vapply(c("psych", "lavaan", "semTools", "psymetrics", "dplyr", "tidyr"),
             function(package) as.character(utils::packageVersion(package)), character(1)))
cat("\nPASS: all documented synthetic checks completed\n")
