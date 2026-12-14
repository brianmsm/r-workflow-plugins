# Exercise the published snippets directly, including their input contracts.
run_examples <- function(path) {
  lines <- readLines(path)
  starts <- which(lines == "```r")
  ends <- which(lines == "```")
  stopifnot(length(starts) == length(ends), length(starts) > 0)
  for (i in seq_along(starts)) {
    code <- lines[(starts[i] + 1):(ends[i] - 1)]
    eval(parse(text = code), envir = parent.frame())
  }
}

run_examples("plugins/r-applied-analysis/skills/r-regression-analysis/references/categorical-outcomes.md")
stopifnot(
  satisfaction$convergence$code == 0,
  all(diff(satisfaction$alpha) > 0),
  nrow(ordinal::nominal_test(satisfaction)) == 4,
  department$convergence == 0
)
observed <- prop.table(margin.table(UCBAdmissions, c(2, 3)), 1)
estimated <- predict(department, data.frame(Gender = rownames(observed)), type = "probs")
stopifnot(max(abs(estimated - observed)) < 0.0001)

arms <- data.frame(
  mean_treatment = c(4, 3), mean_control = c(3, 4),
  sd_treatment = 1, sd_control = 1,
  n_treatment = 25, n_control = 25
)
run_examples("plugins/r-meta-analysis/skills/r-meta-analysis/SKILL.md")
run_examples("plugins/r-meta-analysis/skills/r-meta-analysis/references/effects.md")
prediction <- predict(average)
independent_mean <- with(writing, weighted.mean(yi, 1 / (vi + average$tau2)))
nested_coefficient <- coef(summary(nested))
district_df <- length(unique(schools$district)) - 1L
containment_p <- 2 * pt(abs(nested_coefficient$tval), district_df, lower.tail = FALSE)
stopifnot(
  all(effects$vi > 0), abs(sum(effects$yi)) < 1e-8,
  effects$yi[1] > 0, effects$yi[1] < 1,
  average$k == 48, abs(coef(average) - independent_mean) < 1e-8,
  prediction$ci.lb > 0, prediction$pi.lb < 0,
  nested$k == 56, all(nested$sigma2 > 0),
  abs(nested_coefficient$pval - containment_p) < 1e-10
)

# Independent arithmetic checks the scales of the documented methods.
check_conversions <- function() {
  path <- tempfile(fileext = ".pdf")
  pdf(path, width = 9, height = 6)
  on.exit({
    dev.off()
    unlink(path)
  })
  run_examples("plugins/r-meta-analysis/skills/r-meta-analysis/references/conversions-and-displays.md")
  raw <- predict(synthesis)
  shown <- predict(synthesis, transf = transf.ztor)
  stopifnot(
    max(abs(log_ratios$yi - log(reported$ratio))) < 1e-10,
    max(abs(log_ratios$vi - (log(2) / qnorm(0.975))^2)) < 1e-8,
    synthesis$k == 13,
    max(abs(correlations$yi - atanh(studies$ri))) < 1e-10,
    max(abs(correlations$vi - 1 / (studies$ni - 3))) < 1e-10
  )
  for (field in c("pred", "ci.lb", "ci.ub", "pi.lb", "pi.ub")) {
    stopifnot(length(raw[[field]]) == 1, length(shown[[field]]) == 1,
              abs(shown[[field]] - tanh(raw[[field]])) < 1e-10)
  }
}
check_conversions()
