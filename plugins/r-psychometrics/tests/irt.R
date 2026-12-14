# Run from the repository root with mirt available.
# Rscript --vanilla plugins/r-psychometrics/tests/irt.R

source("plugins/r-psychometrics/tests/reference-code.R")

references <- "plugins/r-psychometrics/skills/r-irt/references"

run_example <- function(file, section, examples) {
  code <- reference_code(file.path(references, file), section)
  for (expression in parse(text = code)) {
    result <- eval(expression, examples)
    if (inherits(result, "trellis")) print(result)
  }
}

check_examples <- function() {
  plot_file <- tempfile(fileext = ".pdf")
  pdf(plot_file)
  device <- dev.cur()
  on.exit({
    if (device %in% dev.list()) dev.off(device)
    unlink(plot_file)
  })

  examples <- new.env()
  run_example("example-data.md", "Binary responses", examples)
  run_example("models.md", "Binary responses", examples)
  run_example("diagnostics-and-scoring.md", "Binary fit", examples)
  run_example("example-data.md", "Ordered responses", examples)
  run_example("models.md", "Ordered responses", examples)
  run_example("diagnostics-and-scoring.md", "Ordered fit", examples)

  dev.off(device)
  stopifnot(file.info(plot_file)$size > 0)
  examples
}

# Fail on unexpected warnings during calibration or diagnostics.
options(warn = 2)
examples <- check_examples()

near <- function(actual, expected, tolerance = 1e-7) {
  stopifnot(
    length(actual) == length(expected),
    all(is.finite(actual)),
    all(is.finite(expected)),
    max(abs(actual - expected)) < tolerance
  )
}

check_fit <- function(fit, items) {
  stopifnot(
    extract.mirt(fit, "converged"),
    identical(extract.mirt(fit, "rowID"), seq_len(nrow(items))),
    identical(extract.mirt(fit, "itemnames"), colnames(items))
  )
}

check_diagnostics <- function(global, item_fit, q3, items) {
  stopifnot(
    global$df > 0,
    is.finite(global$M2),
    is.finite(global$p),
    identical(as.character(item_fit$item), colnames(items)),
    all(item_fit$df.S_X2 > 0),
    all(is.finite(item_fit$p.S_X2)),
    identical(dim(q3), rep(ncol(items), 2)),
    all(is.finite(q3[lower.tri(q3)]))
  )
  near(q3, t(q3))
}

# Integrate the likelihood of an observed pattern against a standard-normal
# prior on a finer grid than mirt's scoring grid.
check_posterior <- function(fit, items, scores) {
  theta <- seq(-8, 8, by = .01)
  log_weights <- dnorm(theta, log = TRUE)
  for (j in seq_len(ncol(items))) {
    probability <- probtrace(extract.item(fit, j), matrix(theta))
    log_weights <- log_weights + log(probability[, items[1, j] + 1])
  }
  weights <- exp(log_weights)
  weights <- weights / sum(weights)
  mean <- sum(theta * weights)
  sd <- sqrt(sum((theta - mean)^2 * weights))
  stopifnot(
    identical(dim(scores), c(nrow(items), 2L)),
    identical(colnames(scores), c("F1", "SE_F1")),
    all(is.finite(scores)),
    all(scores[, "SE_F1"] > 0)
  )
  near(scores[1, ], c(mean, sd), tolerance = 1e-5)

  selected <- c(5, 1, 3)
  rescored <- fscores(fit, method = "EAP", response.pattern = items[selected, ])
  near(rescored, scores[selected, ], tolerance = 1e-5)
}

with(examples, {
  stopifnot(
    identical(dim(binary_items), c(1200L, 10L)),
    identical(dim(ordered_items), c(1200L, 10L)),
    all(apply(binary_items, 2, function(item) setequal(item, 0:1))),
    all(apply(ordered_items, 2, function(item) setequal(item, 0:3)))
  )
  check_fit(fit_2pl, binary_items)
  check_fit(fit_rasch, binary_items)
  check_fit(fit_grm, ordered_items)
  check_fit(fit_gpcm, ordered_items)

  binary_coef <- coef(fit_2pl, IRTpars = TRUE, simplify = TRUE)
  rasch_coef <- coef(fit_rasch, IRTpars = TRUE, simplify = TRUE)
  graded_coef <- coef(fit_grm, IRTpars = TRUE, simplify = TRUE)
  credit_coef <- coef(fit_gpcm, simplify = TRUE)
  near(c(binary_coef$means, binary_coef$cov), c(0, 1))
  near(c(graded_coef$means, graded_coef$cov), c(0, 1))
  near(c(credit_coef$means, credit_coef$cov), c(0, 1))
  near(rasch_coef$means, 0)
  near(rasch_coef$items[, "a"], rep(1, ncol(binary_items)))
  stopifnot(rasch_coef$cov > 0, abs(rasch_coef$cov - 1) > .05)

  fit_pcm <- mirt(ordered_items, 1, itemtype = "Rasch", verbose = FALSE)
  pcm_coef <- coef(fit_pcm, simplify = TRUE)
  check_fit(fit_pcm, ordered_items)
  near(pcm_coef$items[, "a1"], rep(1, ncol(ordered_items)))
  stopifnot(pcm_coef$cov > 0, abs(pcm_coef$cov - 1) > .05)

  raw_2pl <- coef(fit_2pl, simplify = TRUE)$items
  near(binary_coef$items[, "b"], -raw_2pl[, "d"] / raw_2pl[, "a1"])

  theta <- matrix(seq(-2, 2, by = .5))
  binary_item <- extract.item(fit_2pl, 1)
  a <- binary_coef$items[1, "a"]
  b <- binary_coef$items[1, "b"]
  prob <- plogis(a * (theta - b))
  near(probtrace(binary_item, theta)[, 2], prob)
  near(iteminfo(binary_item, theta), a^2 * prob * (1 - prob))

  thresholds <- graded_coef$items[1, c("b1", "b2", "b3")]
  stopifnot(all(diff(thresholds) > 0))
  cumulative <- plogis(graded_coef$items[1, "a"] * outer(theta[, 1], thresholds, "-"))
  category <- cbind(1, cumulative) - cbind(cumulative, 0)
  near(probtrace(extract.item(fit_grm, 1), theta), category)

  steps <- credit_coef$items[1, c("b1", "b2", "b3")]
  credit_prob <- probtrace(extract.item(fit_gpcm, 1), theta)
  adjacent_logits <- log(credit_prob[, 2:4] / credit_prob[, 1:3])
  near(adjacent_logits, credit_coef$items[1, "a1"] * outer(theta[, 1], steps, "-"))

  check_diagnostics(global_2pl, items_2pl, q3_2pl, binary_items)
  check_diagnostics(global_grm, items_grm, q3_grm, ordered_items)
  for (fit in list(fit_2pl, fit_grm)) {
    information <- testinfo(fit, theta)
    stopifnot(all(is.finite(information)), all(information > 0))
    near(information, rowSums(testinfo(fit, theta, individual = TRUE)))
  }

  check_posterior(fit_2pl, binary_items, scores_2pl)
  check_posterior(fit_grm, ordered_items, scores_grm)

  # Less response evidence increases posterior uncertainty for this pattern.
  complete_pattern <- rep(1, ncol(binary_items))
  partial_pattern <- complete_pattern
  partial_pattern[4:10] <- NA
  new_scores <- fscores(fit_2pl, response.pattern = rbind(complete_pattern, partial_pattern))
  stopifnot(
    all(is.finite(new_scores)),
    new_scores[2, "SE_F1"] > new_scores[1, "SE_F1"],
    abs(new_scores[2, "F1"]) < abs(new_scores[1, "F1"])
  )

  # A four-item graded model has too few M2* degrees of freedom but supports C2.
  short_grm <- mirt(ordered_items[, 1:4], 1, itemtype = "graded", verbose = FALSE)
  m2_star_error <- tryCatch(M2(short_grm, type = "M2*"), error = conditionMessage)
  short_c2 <- M2(short_grm, type = "C2")
  stopifnot(
    extract.mirt(short_grm, "converged"),
    is.character(m2_star_error),
    grepl("too few degrees of freedom", m2_star_error, fixed = TRUE),
    short_c2$df == 2,
    is.finite(short_c2$M2)
  )

  # Keep partially observed people in the calibration and test S-X2 feasibility.
  incomplete <- binary_items
  incomplete[seq(1, nrow(incomplete), by = 10), 1] <- NA
  fit_incomplete <- mirt(incomplete, 1, itemtype = "2PL", verbose = FALSE)
  check_fit(fit_incomplete, incomplete)
  item_error <- tryCatch(itemfit(fit_incomplete, fit_stats = "S_X2"), error = conditionMessage)
  stopifnot(
    is.character(item_error),
    grepl("missing data", item_error, fixed = TRUE),
    is.finite(M2(fit_incomplete, type = "M2")$M2),
    all(is.finite(itemfit(fit_incomplete, fit_stats = "S_X2", na.rm = TRUE)$S_X2))
  )

  # Add a deliberately dependent pair without making the items duplicates.
  dependent <- binary_items
  set.seed(282)
  copied <- sample(seq_len(nrow(dependent)), 450)
  dependent[copied, 2] <- dependent[copied, 1]
  fit_dependent <- mirt(dependent, 1, itemtype = "2PL", verbose = FALSE)
  check_fit(fit_dependent, dependent)
  q3_dependent <- residuals(fit_dependent, type = "Q3", verbose = FALSE)
  stopifnot(
    q3_dependent[2, 1] == max(q3_dependent[lower.tri(q3_dependent)]),
    q3_dependent[2, 1] > q3_2pl[2, 1]
  )

  cat("mirt", as.character(packageVersion("mirt")), "\n")
  cat("Binary M2 df:", global_2pl$df, "| ordered C2 df:", global_grm$df, "\n")
  cat("Four-item C2 df:", short_c2$df, "| complete cases for S-X2:", sum(complete.cases(incomplete)), "\n")
  cat("Q3 for the copied pair before and after:", q3_2pl[2, 1], q3_dependent[2, 1], "\n")
  cat("IRT examples, coefficient and score metrics, information, and diagnostics passed.\n")
})
