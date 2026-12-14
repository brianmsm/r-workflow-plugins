# From the repository root:
# Rscript --vanilla plugins/r-applied-analysis/tests/missing.R plugins/r-applied-analysis
# Replays the documented synthetic examples. Assertions stay in this runner.

plugin_root <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(plugin_root)) stop("Supply the r-applied-analysis plugin directory.")
options(warn = 2)

reference_root <- file.path(plugin_root, "skills", "r-missing-data", "references")
references <- c(
  "imputation-specification.md",
  "pooling-and-reporting.md",
  "strategy-and-sensitivity.md"
)

replay <- function() {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  outputs <- list()
  for (reference in references) {
    lines <- readLines(file.path(reference_root, reference))
    for (start in which(lines == "```r")) {
      end <- which(seq_along(lines) > start & lines == "```")[1]
      if (is.na(end)) stop("Unclosed R fence in ", reference)
      for (expression in parse(text = lines[seq.int(start + 1L, end - 1L)])) {
        result <- withVisible(eval(expression, envir = .GlobalEnv))
        if (result$visible) {
          outputs[[deparse1(expression)]] <- result$value
          if (inherits(result$value, "trellis")) print(result$value)
        }
      }
    }
  }
  outputs
}
outputs <- replay()
cat("PASS: documented R examples and diagnostic plots executed\n")

check_equal <- function(label, actual, expected) {
  if (!isTRUE(all.equal(unname(actual), unname(expected), tolerance = 1e-8))) {
    stop(label, ": numerical disagreement")
  }
  cat("PASS:", label, "\n")
}

check_true <- function(label, value) {
  if (!isTRUE(value)) stop(label)
  cat("PASS:", label, "\n")
}

manual_pool <- function(estimates, variances, df_complete) {
  m <- length(estimates)
  qbar <- mean(estimates)
  ubar <- mean(variances)
  b <- sum((estimates - qbar)^2) / (m - 1)
  total <- ubar + (1 + 1 / m) * b
  lambda <- (total - ubar) / total
  df_old <- (m - 1) / lambda^2
  df_observed <- df_complete * (df_complete + 1) / (df_complete + 3) * (1 - lambda)
  df <- 1 / (1 / df_old + 1 / df_observed)
  se <- sqrt(total)
  list(
    qbar = qbar, ubar = ubar, b = b, total = total, se = se, df = df,
    interval = qbar + c(-1, 1) * qt(0.975, df) * se
  )
}

q <- c(1, 2, 4, 5)
u <- c(0.7, 0.9, 1.1, 1.3)
known <- pool.scalar(q, u, n = 20, k = 3)
known_manual <- manual_pool(q, u, 17)
check_equal("known Rubin point estimate and variance components",
            c(known$qbar, known$ubar, known$b, known$t), c(3, 1, 10 / 3, 31 / 6))
check_equal("known Barnard-Rubin df and t interval",
            c(known$df, known$qbar + qt(c(0.025, 0.975), known$df) * sqrt(known$t)),
            c(known_manual$df, known_manual$interval))

check_equal("eligible records and missingness by variable",
            c(nrow(imputation_data), colSums(is.na(imputation_data))),
            c(320, 0, 0, 74, 91, 0))
check_equal("complete-case model denominator",
            nobs(score_complete), sum(complete.cases(imputation_data[c("group", "baseline", "score")])))
patterns <- head(outputs[["md.pattern(imputation_data, plot = FALSE)"]], -1L)
pattern_counts <- setNames(as.integer(rownames(patterns)), paste0(patterns[, "baseline"], patterns[, "score"]))
group_missing <- outputs[["with(imputation_data, table(group, score_missing = is.na(score)))"]]
check_equal("missingness pattern and group counts shown in the examples",
            c(pattern_counts[c("11", "10", "01", "00")],
              group_missing[c("Control", "Program"), c("FALSE", "TRUE")]),
            c(178, 68, 51, 23, 121, 108, 35, 56))
check_true("configured imputation targets and predictors",
           identical(imputations$method, c(group = "", auxiliary = "", baseline = "pmm",
                                           score = "norm", event = "")) &&
             identical(imputations$predictorMatrix, mice::make.predictorMatrix(imputation_data)) &&
             imputations$predictorMatrix["baseline", "event"] == 1L &&
             imputations$predictorMatrix["baseline", "score"] == 1L &&
             !"id" %in% names(imputations$data))
check_true("trace and density displays and clear primary event log",
           inherits(outputs[["plot(imputations)"]], "trellis") &&
             inherits(outputs[["densityplot(imputations, ~baseline + score)"]], "trellis") &&
             all(is.finite(imputations$chainMean[c("baseline", "score"), , ])) &&
             all(is.finite(imputations$chainVar[c("baseline", "score"), , ])) &&
             is.null(imputations$loggedEvents))

# A skipped auxiliary must not silently change who enters the analysis.
probe <- imputation_data
probe$auxiliary[is.na(probe$score)] <- NA_real_
probe_methods <- make.method(probe)
probe_methods["auxiliary"] <- ""
probe_predictors <- make.predictorMatrix(probe)
probe_predictors[, "auxiliary"] <- 0L
probe_fit <- mice(
  probe, method = probe_methods, predictorMatrix = probe_predictors,
  m = 2, maxit = 2, seed = 121, printFlag = FALSE
)
probe_fits <- with(probe_fit, lm(score ~ baseline + group))
for (model in getfit(probe_fits)) {
  check_true("unused incomplete auxiliary preserves rows and categorical contrasts",
             nobs(model) == nrow(probe) && "groupProgram" %in% names(coef(model)))
}

observed <- !is.na(imputation_data)
completed_draws <- list(MAR = complete(imputations, "all"), MNAR = complete(mnar_imputations, "all"))
for (draws in completed_draws) {
  for (draw in draws) {
    preserved <- vapply(names(draw), function(column) {
      rows <- observed[, column]
      identical(draw[[column]][rows], imputation_data[[column]][rows])
    }, logical(1))
    if (anyNA(draw) || !all(preserved)) {
      stop("Completed data must fill the targets and preserve observed cells")
    }
    if (!all(draw$baseline[!observed[, "baseline"]] %in% imputation_data$baseline[observed[, "baseline"]])) {
      stop("Predictive mean matching must use observed baseline donors")
    }
  }
}
cat("PASS: all MAR and MNAR draws complete, observed cells preserved and PMM donors valid\n")

for (fits in lapply(list(score_fits, event_fits, mnar_score_fits), getfit)) {
  check_true("same full sample and coefficient names per imputation",
             length(fits) == 40L &&
               all(vapply(fits, nobs, numeric(1)) == 320) &&
               all(vapply(fits, df.residual, numeric(1)) == 317) &&
               all(vapply(fits, function(fit) {
                 identical(rownames(model.frame(fit)), rownames(imputation_data)) &&
                   identical(names(coef(fit)), c("(Intercept)", "groupProgram", "baseline")) &&
                   all(is.finite(coef(fit)))
               }, logical(1))))
}
check_true("binary likelihood fits converged",
           all(vapply(getfit(event_fits), function(fit) fit$converged, logical(1))))

for (model in c("score", "event", "mnar_score")) {
  fits <- getfit(get(paste0(model, "_fits")))
  report <- switch(model,
    score = outputs[["summary(score_pool, conf.int = TRUE)"]],
    event = outputs[["summary(event_pool, conf.int = TRUE)"]],
    mnar_score = outputs[["summary(pool(mnar_score_fits), conf.int = TRUE)"]]
  )
  term <- "groupProgram"
  estimates <- vapply(fits, function(fit) coef(fit)[[term]], numeric(1))
  variances <- vapply(fits, function(fit) vcov(fit)[term, term], numeric(1))
  manual <- manual_pool(estimates, variances, 317)
  group_row <- report[report$term == term, ]
  check_equal(paste(model, "pooled native estimate, SE, df and interval"),
              as.numeric(group_row[c("estimate", "std.error", "df", "conf.low", "conf.high")]),
              c(manual$qbar, manual$se, manual$df, manual$interval))
}

log_odds <- outputs[["summary(event_pool, conf.int = TRUE)"]]
odds <- outputs[["summary(event_pool, conf.int = TRUE, exponentiate = TRUE)"]]
scale_columns <- c("estimate", "conf.low", "conf.high")
inference_columns <- c("std.error", "df", "statistic", "p.value")
check_equal("odds ratio and interval exponentiate pooled log quantities",
            as.matrix(odds[scale_columns]), exp(as.matrix(log_odds[scale_columns])))
check_equal("odds ratio display retains log-scale SE and inference",
            as.matrix(odds[inference_columns]), as.matrix(log_odds[inference_columns]))

profiles <- data.frame(group = c("Control", "Program"), baseline = c(10, 11))
predicted <- vapply(getfit(score_fits), function(fit) {
  unname(diff(predict(fit, newdata = profiles)))
}, numeric(1))
profile_variance <- vapply(getfit(score_fits), function(fit) {
  new_design <- model.matrix(delete.response(terms(fit)), profiles)
  difference <- new_design[2, ] - new_design[1, ]
  sum(outer(difference, difference) * vcov(fit))
}, numeric(1))
contrast_manual <- manual_pool(predicted, profile_variance, 317)
check_true("pooled profile grid retains the specified contrast order",
           identical(as.character(as.data.frame(profile_grid)$group),
                     c("Control", "Program", "Control", "Program")) &&
             identical(as.data.frame(profile_grid)$baseline, c(10, 10, 11, 11)))
check_equal("pooled profile contrast agrees with independent scalar pooling",
            as.numeric(profile_contrast[c("estimate", "SE", "df", "lower.CL", "upper.CL")]),
            c(contrast_manual$qbar, contrast_manual$se, contrast_manual$df, contrast_manual$interval))

rating_draws <- complete(ratings, "all")
for (draw in rating_draws) {
  check_true("structural NAs retained and eligible missing values filled",
             identical(is.na(draw$rating), !session$attended) &&
               identical(draw$rating[!is.na(session$rating)], na.omit(session$rating) |> as.numeric()))
}
blanket_ratings <- mice(
  session,
  method = ratings$method,
  predictorMatrix = rating_predictors,
  m = 5,
  maxit = 1,
  seed = 204,
  printFlag = FALSE
)
check_true("blanket imputation creates invalid nonattendee ratings",
           all(!is.na(complete(blanket_ratings, 1)$rating[!session$attended])))

missing_score <- !observed[, "score"]
mar_scores <- vapply(completed_draws$MAR, function(draw) draw$score[missing_score], numeric(sum(missing_score)))
mnar_scores <- vapply(completed_draws$MNAR, function(draw) draw$score[missing_score], numeric(sum(missing_score)))
delta <- mean(mnar_scores - mar_scores)
check_true("negative conditional score shift lowers imputations without logged events",
           delta < -2 && delta > -4 && is.null(mnar_imputations$loggedEvents))

cat("Validated with", R.version.string, "and",
    paste(c("mice", "broom", "dplyr", "emmeans", "parameters"),
          vapply(c("mice", "broom", "dplyr", "emmeans", "parameters"), function(package) {
            as.character(packageVersion(package))
          }, character(1)), collapse = ", "), "\n")
