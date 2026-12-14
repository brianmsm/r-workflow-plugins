# From the repository root: Rscript --vanilla plugins/r-applied-analysis/tests/mixed.R
# Replay the public synthetic examples, then audit the numerical targets.
reference_root <- "plugins/r-applied-analysis/skills/r-mixed-models/references"
reference_files <- c(
  "example-inputs.md", "../SKILL.md", "gaussian-mixed-models.md",
  "binary-mixed-models.md", "diagnostics.md"
)

documented_outputs <- local({
  old_options <- options(warn = 2)
  on.exit(options(old_options), add = TRUE)
  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  outputs <- list()
  for (file in reference_files) {
    lines <- readLines(file.path(reference_root, file))
    for (start in which(lines == "```r")) {
      end <- which(seq_along(lines) > start & lines == "```")[1L]
      if (is.na(end)) stop("Unclosed R fence in ", file)
      for (expr in parse(text = lines[seq.int(start + 1L, end - 1L)])) {
        result <- withVisible(eval(expr, envir = .GlobalEnv))
        if (result$visible) outputs[[deparse1(expr)]] <- result$value
      }
    }
  }
  outputs
})

documented <- function(expr) {
  key <- deparse1(substitute(expr))
  result <- documented_outputs[[key]]
  if (is.null(result)) stop("Missing documented output: ", key)
  result
}

check_equal <- function(label, actual, expected, tolerance = 1e-6) {
  comparison <- all.equal(as.numeric(actual), as.numeric(expected), tolerance = tolerance)
  if (!isTRUE(comparison)) stop(label, ": ", comparison)
}

# The balanced schedule gives independent within- and between-person estimates.
stopifnot(isREML(score_fit), nobs(score_fit) == 180L,
          nlevels(scores$person) == 36L, all(table(scores$person) == 5L))
within_week <- scores$week - ave(scores$week, scores$person)
within_score <- scores$score - ave(scores$score, scores$person)
sxx <- sum(within_week^2)
slope <- sum(within_week * within_score) / sxx
cluster_means <- tapply(scores$score, scores$person, mean)
intercept <- mean(cluster_means) - slope * mean(scores$week)
within_sse <- sum((within_score - slope * within_week)^2)
groups <- length(cluster_means)
within_dimension <- nrow(scores) - groups
# Without week the entire within-person sum of squares estimates residual variance.
null_residual <- sum(within_score^2) / within_dimension
null_between <- var(cluster_means) - null_residual / 5
null_icc <- documented(performance::icc(null_fit))
stopifnot(isREML(null_fit), nobs(null_fit) == nrow(scores), length(fixef(null_fit)) == 1L)
check_equal("Null ICC", null_icc$ICC_adjusted, null_between / (null_between + null_residual))

residual_variance <- within_sse / (within_dimension - 1L)
random_variance <- var(cluster_means) - residual_variance / 5

linear_summary <- documented(summary(score_fit))
check_equal("Gaussian fixed estimates", fixef(score_fit), c(intercept, slope))
check_equal("Extracted Gaussian fixed estimates and SEs",
            coef(linear_summary)[, c("Estimate", "Std. Error")],
            c(intercept, slope, sqrt(var(cluster_means) / groups +
                                      mean(scores$week)^2 * residual_variance / sxx),
              sqrt(residual_variance / sxx)))
check_equal("REML variance components",
            c(VarCorr(score_fit)[["person"]]["(Intercept)", "(Intercept)"], sigma(score_fit)^2),
            c(random_variance, residual_variance))
score_icc <- documented(performance::icc(score_fit))
check_equal("Adjusted and unadjusted ICC",
            c(score_icc$ICC_adjusted, score_icc$ICC_unadjusted),
            random_variance / (random_variance + residual_variance + c(0, var(slope * scores$week))))

# In this interior, balanced case the between-person likelihood cancels.
# The ML profile changes only the within-person sum of squares.
ci <- documented(confint(score_fit, parm = "week", method = "profile"))
profile_radius <- sqrt(within_sse * expm1(qchisq(0.95, 1) / within_dimension) / sxx)
check_equal("95% ML profile interval", ci, slope + c(-1, 1) * profile_radius, 2e-4)

null_rows <- model.frame(score_null_ml)
week_rows <- model.frame(score_week_ml)
stopifnot(!isREML(score_null_ml), !isREML(score_week_ml),
          identical(rownames(null_rows), rownames(week_rows)),
          identical(model.response(null_rows), model.response(week_rows)),
          identical(getME(score_null_ml, "Zt"), getME(score_week_ml, "Zt")))
lrt <- documented(anova(score_null_ml, score_week_ml))
lr <- within_dimension * log1p(slope^2 * sxx / within_sse)
check_equal("Fixed-effect LRT and df", unlist(lrt["score_week_ml", c("Chisq", "Df")]), c(lr, 1))
check_equal("Fixed-effect LRT log p-value", log(lrt["score_week_ml", "Pr(>Chisq)"]),
            pchisq(lr, 1, lower.tail = FALSE, log.p = TRUE))
score_null_reml <- update(score_null_ml, REML = TRUE)
score_week_reml <- update(score_week_ml, REML = TRUE)
default_refit <- anova(score_null_reml, score_week_reml)
check_equal("Default REML-to-ML comparison agrees", default_refit["score_week_reml", "Chisq"], lr)

# In the tested performance release, the singular-fit branch reports optimizer
# success and leaves its gradient diagnostic unavailable.
stopifnot(documented(isSingular(boundary_fit)),
          isTRUE(performance::check_convergence(boundary_fit)),
          length(getME(boundary_fit, "theta")) == 1L,
          !isSingular(score_fit), !isSingular(binary_fit),
          isTRUE(performance::check_convergence(score_fit)),
          isTRUE(performance::check_convergence(binary_fit)))
check_equal("Boundary fit preserves the zero-variance term",
            VarCorr(boundary_fit)[["person"]]["(Intercept)", "(Intercept)"], 0)

# Force an optimizer failure in a fit with positive random-intercept variance.
optimizer_warnings <- character()
limited_fit <- withCallingHandlers(
  update(score_fit, control = lmerControl(optimizer = "nloptwrap", optCtrl = list(maxeval = 1))),
  warning = function(warning) {
    optimizer_warnings <<- c(optimizer_warnings, conditionMessage(warning))
    invokeRestart("muffleWarning")
  }
)
stopifnot(!isSingular(limited_fit), any(grepl("NLOPT_MAXEVAL_REACHED", optimizer_warnings)))

stopifnot(identical(names(person_influence$converged), levels(scores$person)),
          all(documented(person_influence$converged)),
          length(simulated_spread) == 199L, all(is.finite(simulated_spread)))
one_deletion <- update(score_fit, subset = person != "1")
check_equal("Person-deletion week DFBETAS",
            dfbetas(person_influence)["1", "week"],
            (fixef(one_deletion)[["week"]] - slope) / sqrt(vcov(one_deletion)["week", "week"]))

binary_beta <- fixef(binary_fit)
binary_eta <- binary_beta[["(Intercept)"]] + observed_person$cue * binary_beta[["cue"]]
binary_intercept <- ranef(binary_fit, condVar = FALSE)[["person"]][
  as.character(observed_person$person), "(Intercept)"
]
binary_table <- documented(parameters::model_parameters(
  binary_fit, effects = "fixed", exponentiate = TRUE, ci_method = "wald"
))
cue_row <- binary_table[binary_table$Parameter == "cue", ]
check_equal("Binary conditional odds ratio and Wald interval",
            c(cue_row$Coefficient, cue_row$CI_low, cue_row$CI_high),
            exp(c(binary_beta[["cue"]], confint(binary_fit, parm = "cue", method = "Wald"))))
check_equal("Known person's conditional probability", known_probability,
            plogis(binary_eta + binary_intercept))
check_equal("Zero-effects log odds", zero_log_odds, binary_eta)
check_equal("Unseen level with zero-effect fallback",
            predict(binary_fit, new_person, re.form = NULL,
                    allow.new.levels = TRUE, type = "response"),
            plogis(binary_eta))
stopifnot(inherits(try(predict(binary_fit, new_person, re.form = NULL), silent = TRUE),
                   "try-error"))

# Independent quadrature on a uniform probability grid transformed to N(0, 1).
normal_grid <- qnorm(ppoints(100000, a = 0.5))
binary_random_sd <- attr(VarCorr(binary_fit)[["person"]], "stddev")[["(Intercept)"]]
grid_probability <- mean(plogis(binary_eta + binary_random_sd * normal_grid))
check_equal("Integrated new-person response probability", integrated_probability,
            grid_probability)
targets <- c(known_probability, plogis(zero_log_odds), integrated_probability)
stopifnot(all(targets > 0 & targets < 1), min(diff(sort(targets))) > 0.01)

cat("Mixed-model examples and numerical contracts passed with", R.version.string, "\n",
    "lme4", as.character(packageVersion("lme4")),
    "and performance", as.character(packageVersion("performance")), "\n")
