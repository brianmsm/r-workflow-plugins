# Run from the plugin directory: Rscript --vanilla tests/synthetic-power.R
run_examples <- function(path) {
  lines <- readLines(path)
  starts <- which(lines == "```r")
  ends <- which(lines == "```")
  examples <- new.env()
  for (start in starts) {
    end <- min(ends[ends > start])
    eval(parse(text = lines[seq.int(start + 1L, end - 1L)]), envir = examples)
  }
  examples
}

synthetic <- run_examples("skills/r-synthetic-data/references/worked-generators.md")
with(synthetic, {
  stopifnot(
    nrow(class_data) == 2 * n_per_group,
    !anyDuplicated(class_data$id),
    all(table(class_data$group) == n_per_group),
    all(class_data$age %in% 20:65),
    !anyNA(class_data$score),
    anyNA(class_data$follow_up),
    isTRUE(all.equal(colMeans(constrained_sample), target_mean)),
    isTRUE(all.equal(unname(cov(constrained_sample)), target_covariance)),
    !isTRUE(all.equal(unname(cov(random_sample)), target_covariance)),
    identical(names(items), names(loadings)),
    all(vapply(items, is.ordered, logical(1))),
    all(vapply(items, function(item) all(table(item) > 0), logical(1))),
    all(abs(diag(cov(responses)) - 1) < 0.18)
  )
  estimated_effects <- coef(lm(score ~ group + age, data = class_data))
  stopifnot(abs(estimated_effects["groupprogram"] - 6) < 2)
  stopifnot(abs(estimated_effects["age"] - 0.4) < 0.10)
  target_correlation <- tcrossprod(loadings)
  off_diagonal <- upper.tri(target_correlation)
  stopifnot(all(abs(cor(responses) - target_correlation)[off_diagonal] < 0.12))
})

power <- run_examples("skills/r-power-analysis/references/planning-examples.md")
# Verify both tails independently from the noncentral t sampling distribution.
two_tail_power <- function(n) {
  df <- 2 * n - 2
  critical <- qt(0.975, df)
  noncentrality <- (4 / 10) * sqrt(n / 2)
  pt(-critical, df, ncp = noncentrality) +
    pt(critical, df, ncp = noncentrality, lower.tail = FALSE)
}

with(power, {
  achieved_power <- sensitivity_power[effects == 4]
  stopifnot(
    n_per_arm == 100,
    abs(achieved_power - two_tail_power(n_per_arm)) < 1e-10,
    achieved_power >= 0.8,
    two_tail_power(n_per_arm - 1L) < 0.8,
    length(achieved_power) == 1L,
    length(sensitivity_power) == length(effects),
    all(diff(sensitivity_power) > 0),
    n_analyzable == 97,
    n_to_recruit == 115,
    planned_half_width <= 2,
    critical_value * population_sd / sqrt(n_analyzable - 1L) > 2,
    nrow(results) == 120,
    !anyDuplicated(results[c("n", "association", "attempt")]),
    all(summary_table$n_attempted == 30),
    all(summary_table$n_rejected <= summary_table$n_usable),
    all(summary_table$joint_rate <= summary_table$conditional_rate),
    all(summary_table$joint_rate >= summary_table$mc_lower),
    all(summary_table$joint_rate <= summary_table$mc_upper),
    min(summary_table$joint_rate[summary_table$association == 0.3]) >
      max(summary_table$joint_rate[summary_table$association == 0])
  )

  cells_with_failures <- data.frame(
    n = 150, association = 0.3,
    status = c("usable", "nonconverged", "usable", "inadmissible"),
    p_value = c(0.01, NA, 0.07, NA)
  )
  partial <- summarize_cell(cells_with_failures)
  all_failed <- summarize_cell(cells_with_failures[c(2, 4), ])
  stopifnot(
    partial$n_attempted == 4,
    partial$n_usable == 2,
    partial$n_rejected == 1,
    partial$conditional_rate == 0.5,
    partial$joint_rate == 0.25,
    all_failed$n_attempted == 2,
    all_failed$n_usable == 0,
    is.na(all_failed$conditional_rate),
    all_failed$joint_rate == 0,
    all_failed$mc_upper > 0
  )

  alternate <- new.env(parent = power)
  alternate$analysis_model <- gsub("reading", "literacy", analysis_model, fixed = TRUE)
  check_target <- one_attempt
  environment(check_target) <- alternate
  set.seed(4752)
  failed_target <- tryCatch(check_target(500, 0.3), error = identity)
  stopifnot(inherits(failed_target, "error"),
            grepl("nrow(target)", conditionMessage(failed_target), fixed = TRUE))

  print(data.frame(n_per_arm, achieved_power, n_analyzable, planned_half_width, n_to_recruit))
  print(summary_table, row.names = FALSE)
})
cat("Synthetic data and power checks passed.\n")
