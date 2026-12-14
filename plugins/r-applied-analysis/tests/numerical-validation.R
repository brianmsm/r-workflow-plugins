# Numerical validation of documented synthetic examples.
# From the repository root:
# Rscript --vanilla plugins/r-applied-analysis/tests/numerical-validation.R plugins/r-applied-analysis
# This developer-only runner reads the named references in dependency order.
# Assertions belong to this test, not to generated researcher analysis scripts.

plugin_root <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(plugin_root)) stop("Supply the plugin directory as the only argument.")
reference_paths <- c(
  "skills/r-descriptive-and-comparative-analysis/references/denominators-and-comparisons.md",
  "skills/r-descriptive-and-comparative-analysis/references/correlation-and-rank-methods.md",
  "skills/r-regression-analysis/references/example-data.md",
  "skills/r-regression-analysis/references/linear-models-and-contrasts.md",
  "skills/r-regression-analysis/references/binary-and-count-models.md",
  "skills/r-regression-analysis/references/categorical-outcomes.md",
  "skills/r-survey-analysis/references/example-data.md",
  "skills/r-survey-analysis/references/design-and-domains.md",
  "skills/r-survey-analysis/references/regression-and-reporting.md"
)
documented_outputs <- list()
for (path in reference_paths) {
  lines <- readLines(file.path(plugin_root, path), warn = FALSE)
  starts <- which(lines == "```r")
  for (start in starts) {
    end <- which(seq_along(lines) > start & lines == "```")[1]
    if (is.na(end)) {
      stop("Unclosed R fence in ", path)
    }
    for (expression in parse(text = lines[seq.int(start + 1L, end - 1L)])) {
      result <- withVisible(eval(expression, envir = .GlobalEnv))
      if (result$visible) {
        documented_outputs[[deparse1(expression)]] <- result$value
      }
    }
  }
}
cat("PASS: all documented R fences execute\n")

documented_output <- function(call) {
  key <- deparse1(substitute(call))
  result <- documented_outputs[[key]]
  if (is.null(result)) {
    stop("Missing documented output: ", key)
  }
  result
}

# Cross-checks stay in this runner rather than in researcher-facing examples.
linear_hc3_native <- lmtest::coeftest(
  linear_fit,
  vcov. = linear_vcov_hc3,
  df = df.residual(linear_fit)
)
survey_linear_ci <- confint(survey_linear_fit)
survey_binary_ci <- confint(survey_binary_fit)
survey_binary_odds <- exp(cbind(
  estimate = coef(survey_binary_fit),
  survey_binary_ci
))

checks <- 0L
check_equal <- function(label, observed, expected, tolerance = 1e-8) {
  if (!isTRUE(all.equal(unname(observed), unname(expected),
                       tolerance = tolerance, check.attributes = FALSE))) {
    stop(label, ": numerical disagreement")
  }
  checks <<- checks + 1L
  cat("PASS:", label, "\n")
}
check_true <- function(label, value) {
  if (!isTRUE(value)) stop(label)
  checks <<- checks + 1L
  cat("PASS:", label, "\n")
}

# Denominators, independent and paired mean contrasts.
check_equal("eligible, observed and missing denominators",
            as.matrix(score_summary[, c("n_eligible", "n_observed", "n_missing")]),
            rbind(c(6, 5, 1), c(6, 5, 1), c(1, 0, 1), c(0, 0, 0)))
check_true("all-missing and empty groups remain explicitly unestimable",
           identical(as.character(score_summary$group), c("A", "B", "C", "D")) &&
             all(is.na(score_summary[3:4, c("mean", "sd", "median", "q1", "q3")])) &&
             identical(score_summary$mean[3:4], c(NA_real_, NA_real_)))
a <- observed_scores$score[observed_scores$group == "A"]
b <- observed_scores$score[observed_scores$group == "B"]
welch_table <- documented_output(broom::tidy(t.test(score ~ group, data = observed_scores)))
v_a <- var(a) / length(a)
v_b <- var(b) / length(b)
welch_se <- sqrt(v_a + v_b)
welch_df <- (v_a + v_b)^2 / (v_a^2 / (length(a) - 1) + v_b^2 / (length(b) - 1))
check_equal("Welch point, SE and df",
            c(welch_table$estimate, welch_table$estimate / welch_table$statistic, welch_table$parameter),
            c(-3.2, welch_se, welch_df))
check_equal("Welch interval", c(welch_table$conf.low, welch_table$conf.high),
            -3.2 + c(-1, 1) * qt(0.975, welch_df) * welch_se)
pair_differences <- complete_pairs$followup - complete_pairs$baseline
pair_counts <- documented_output(
  paired_data |>
    summarise(
      n_eligible = n(),
      n_complete_pairs = sum(!is.na(baseline) & !is.na(followup)),
      n_incomplete_pairs = n_eligible - n_complete_pairs
    )
)
paired_fit <- documented_output(t.test(complete_pairs$followup, complete_pairs$baseline, paired = TRUE))
check_equal("paired denominators and mean difference",
            c(unlist(pair_counts), paired_fit$estimate), c(8, 6, 2, 11 / 6))
check_equal("paired SE", paired_fit$stderr,
            sd(pair_differences) / sqrt(length(pair_differences)))

# Categorical effects and independent calculations of the test statistics.
expected_cells <- outer(rowSums(response_counts), colSums(response_counts)) /
  sum(response_counts)
categorical_fit <- documented_output(association_test)
check_equal("Pearson expected cell counts", documented_output(association_test$expected),
            expected_cells)
proportion_fit <- documented_output(prop.test(
  x = response_counts[, "Yes"],
  n = rowSums(response_counts),
  correct = FALSE
))
fisher_fit <- documented_output(fisher.test(response_counts))
check_equal("Pearson contingency statistic", categorical_fit$statistic,
            sum((response_counts - expected_cells)^2 / expected_cells))
check_equal("two proportions and their direction", proportion_fit$estimate, c(0.36, 0.60))
hyper_prob <- dhyper(0:48, 48, 52, 50)
observed_prob <- dhyper(18, 48, 52, 50)
check_equal("Fisher two-sided fixed-margin probability", fisher_fit$p.value,
            sum(hyper_prob[hyper_prob <= observed_prob * (1 + 1e-7)]))
x_centered <- association_pairs$x - mean(association_pairs$x)
y_centered <- association_pairs$y - mean(association_pairs$y)
association_n <- nrow(association_pairs)
pearson_fit <- documented_output(cor.test(~ x + y, data = association_pairs))
spearman_fit <- documented_output(cor.test(
  ~ x + y,
  data = association_pairs,
  method = "spearman",
  exact = FALSE
))
r_manual <- sum(x_centered * y_centered) /
  sqrt(sum(x_centered^2) * sum(y_centered^2))
check_equal("Pearson N and coefficient", c(association_n, pearson_fit$estimate), c(9, r_manual))
check_equal("Pearson Fisher-transform interval", as.numeric(pearson_fit$conf.int),
            tanh(atanh(r_manual) + c(-1, 1) * qnorm(0.975) / sqrt(association_n - 3)))
check_equal("Spearman ranks", spearman_fit$estimate,
            cor(rank(association_pairs$x), rank(association_pairs$y)))
check_true("native Spearman interval is not fabricated", is.null(spearman_fit$conf.int))
rank_fit <- documented_output(wilcox.test(rank_b, rank_a, exact = FALSE, conf.int = TRUE))
rank_u <- sum(outer(rank_b, rank_a, ">")) + 0.5 * sum(outer(rank_b, rank_a, "=="))
check_equal("Wilcoxon U with ties", rank_fit$statistic, rank_u)

# OLS and explicit HC3 formulas, distinct from the extraction APIs.
X <- model.matrix(linear_fit)
bread <- solve(crossprod(X))
resid_lm <- residuals(linear_fit)
variance_ols <- sum(resid_lm^2) / df.residual(linear_fit) * bread
check_equal("known interaction coefficients", coef(linear_fit), c(40, 3, 4, 1.5))
check_equal("OLS covariance", vcov(linear_fit), variance_ols)
linear_table <- documented_output(parameters::model_parameters(linear_fit))
check_equal("OLS extraction coefficients and SE",
            c(linear_table$Coefficient, linear_table$SE),
            c(coef(linear_fit), sqrt(diag(variance_ols))))
check_equal("OLS extraction df and intervals",
            c(linear_table$df_error, linear_table$CI_low, linear_table$CI_high),
            c(rep(df.residual(linear_fit), ncol(X)),
              coef(linear_fit) - qt(0.975, df.residual(linear_fit)) * sqrt(diag(variance_ols)),
              coef(linear_fit) + qt(0.975, df.residual(linear_fit)) * sqrt(diag(variance_ols))))
h <- rowSums((X %*% bread) * X)
hc3_manual <- bread %*% crossprod(X, X * (resid_lm / (1 - h))^2) %*% bread
check_equal("HC3 covariance formula", linear_vcov_hc3, hc3_manual)
hc3_table <- documented_output(parameters::model_parameters(linear_fit, vcov = linear_vcov_hc3))
check_equal("HC3 reporting keeps coefficients and changes SE",
            c(hc3_table$Coefficient, hc3_table$SE),
            c(coef(linear_fit), sqrt(diag(hc3_manual))))
check_equal("HC3 native versus extracted p-values",
            hc3_table$p, linear_hc3_native[, "Pr(>|t|)"])
hc3_half_width <- qt(0.975, df.residual(linear_fit)) * linear_hc3_native[, "Std. Error"]
check_equal("HC3 residual df and confidence intervals",
            c(hc3_table$df_error, hc3_table$CI_low, hc3_table$CI_high),
            c(rep(df.residual(linear_fit), ncol(X)),
              coef(linear_fit) - hc3_half_width, coef(linear_fit) + hc3_half_width))
linear_performance <- documented_output(
  performance::model_performance(linear_fit, metrics = c("R2", "RMSE"))
)
check_equal("R-squared and RMSE definitions",
            c(linear_performance$R2, linear_performance$RMSE),
            c(1 - sum(resid_lm^2) / sum((linear_sample$score - mean(linear_sample$score))^2),
              sqrt(mean(resid_lm^2))))
L <- cbind(0, 0, 1, c(-1, 0, 1))
contrast_se <- sqrt(diag(L %*% hc3_manual %*% t(L)))
check_equal("specified interaction contrasts and SE",
            c(linear_contrast_table$estimate, linear_contrast_table$SE),
            c(2.5, 4, 5.5, contrast_se))
check_equal("one-family simultaneous contrast intervals",
            c(linear_contrast_table$lower.CL, linear_contrast_table$upper.CL),
            c(c(2.5, 4, 5.5) - qt(1 - 0.05 / 6, 36) * contrast_se,
              c(2.5, 4, 5.5) + qt(1 - 0.05 / 6, 36) * contrast_se))
slope_weights <- rbind(
  Control = c(0, 1, 0, 0),
  Program = c(0, 1, 0, 1),
  Program_minus_Control = c(0, 0, 0, 1)
)
slope_difference_table <- documented_output(
  linear_slopes |>
    contrast("trt.vs.ctrl", ref = "Control") |>
    summary(infer = c(TRUE, TRUE), adjust = "none")
)
slope_estimates <- drop(slope_weights %*% coef(linear_fit))
slope_se <- sqrt(diag(slope_weights %*% hc3_manual %*% t(slope_weights)))
slope_half_width <- qt(0.975, df.residual(linear_fit)) * slope_se
check_equal("conditional slopes and explicit slope difference",
            c(linear_slope_table$baseline.trend, slope_difference_table$estimate),
            slope_estimates)
check_equal("conditional slopes and slope difference carry HC3 uncertainty",
            c(linear_slope_table$SE, slope_difference_table$SE), slope_se)
check_equal("conditional slopes and slope difference use pointwise 95% intervals",
            c(linear_slope_table$lower.CL, slope_difference_table$lower.CL,
              linear_slope_table$upper.CL, slope_difference_table$upper.CL),
            c(slope_estimates - slope_half_width, slope_estimates + slope_half_width))

# Binary coefficient, odds, delta SE and probability contrast are different scales.
check_equal("known binary coefficients", coef(binary_fit), c(log(0.25), log(8 / 3), 0))
X_bin <- model.matrix(binary_fit)
p_bin <- fitted(binary_fit)
V_bin <- solve(crossprod(X_bin, X_bin * p_bin * (1 - p_bin)))
# glm stores QR covariance from the last IRLS working weights; allow its convergence tolerance.
check_equal("binomial information covariance", vcov(binary_fit), V_bin, tolerance = 1e-6)
# Reporting must reproduce the actual fitted object, not recompute a new covariance.
V_bin <- vcov(binary_fit)
binary_counts <- documented_output(
  model.frame(binary_fit) |>
    summarise(n = n(), events = sum(event), nonevents = n - events, .by = group)
)
check_equal("modeled events and non-events by group",
            c(binary_counts$n, binary_counts$events, binary_counts$nonevents),
            c(100, 100, 20, 40, 80, 60))
binary_table <- documented_output(parameters::model_parameters(
  binary_fit,
  exponentiate = TRUE,
  ci_method = "normal"
))
check_equal("odds ratios and transformed SE",
            c(binary_table$Coefficient, binary_table$SE),
            c(exp(coef(binary_fit)), exp(coef(binary_fit)) * sqrt(diag(V_bin))))
check_equal("explicit normal intervals on odds scale",
            c(binary_table$CI_low, binary_table$CI_high),
            c(exp(coef(binary_fit) - qnorm(0.975) * sqrt(diag(V_bin))),
              exp(coef(binary_fit) + qnorm(0.975) * sqrt(diag(V_bin)))))
binary_fit_metrics <- documented_output(
  performance::model_performance(binary_fit, metrics = c("AIC", "R2"))
)
binary_response <- model.response(model.frame(binary_fit))
check_equal("binary AIC and Tjur discrimination",
            c(binary_fit_metrics$AIC, binary_fit_metrics$R2_Tjur),
            c(AIC(binary_fit), mean(p_bin[binary_response == 1]) - mean(p_bin[binary_response == 0])))
check_equal("probabilities at x zero", binary_predictions$prob, c(0.2, 0.4))
binary_link <- predict(
  binary_fit,
  newdata = data.frame(group = c("Control", "Program"), x = 0),
  type = "link",
  se.fit = TRUE
)
check_equal("probability intervals back-transform link-scale Wald endpoints",
            c(binary_predictions$asymp.LCL, binary_predictions$asymp.UCL),
            c(plogis(binary_link$fit - qnorm(0.975) * binary_link$se.fit),
              plogis(binary_link$fit + qnorm(0.975) * binary_link$se.fit)))
binary_risk_expression <- quote(
  binary_grid |>
    regrid(transform = "response") |>
    contrast("trt.vs.ctrl", ref = "Control") |>
    summary(infer = c(TRUE, TRUE), adjust = "none")
)
binary_risk_table <- documented_outputs[[deparse1(binary_risk_expression)]]
risk_gradient <- 0.4 * 0.6 * c(1, 1, 0) - 0.2 * 0.8 * c(1, 0, 0)
risk_se <- sqrt(drop(t(risk_gradient) %*% V_bin %*% risk_gradient))
check_equal("probability contrast delta variance",
            c(binary_risk_table$estimate, binary_risk_table$SE), c(0.2, risk_se))
check_equal("probability contrast interval",
            c(binary_risk_table$asymp.LCL, binary_risk_table$asymp.UCL),
            0.2 + c(-1, 1) * qnorm(0.975) * risk_se)

# Group order can change with factor levels; the named weights must preserve Program - Control.
binary_data_reversed <- binary_data |>
  mutate(group = factor(group, levels = rev(levels(group))))
binary_fit_reversed <- stats::glm(
  event ~ group + x,
  data = binary_data_reversed,
  family = binomial()
)
binary_grid_reversed <- emmeans::emmeans(
  binary_fit_reversed,
  ~ group,
  at = list(x = 0)
)
binary_contrast_reversed <- eval(binary_risk_expression, list(binary_grid = binary_grid_reversed))
check_equal("binary probability contrast keeps Program - Control after reversing levels",
            c(binary_contrast_reversed$estimate, binary_contrast_reversed$SE),
            c(0.2, risk_se))
check_true("binary probability contrast label keeps Program - Control after reversing levels",
           identical(as.character(binary_contrast_reversed$contrast), "Program - Control"))

# Poisson rates, offsets and quasi-likelihood variance.
count_rates <- count_data |>
  group_by(group) |>
  summarise(rate = sum(events) / sum(exposure), .groups = "drop")
rate_by_group <- setNames(count_rates$rate, count_rates$group)
check_equal("Poisson coefficients from count/exposure totals", coef(count_fit),
            c(log(rate_by_group[["Control"]]), log(rate_by_group[["Program"]] / rate_by_group[["Control"]])))
check_equal("exposure-one predictions", predict(count_fit, count_newdata, type = "response"),
            count_rates$rate)
exposure_four <- count_newdata |> mutate(exposure = 4)
check_equal("exposure scales expected counts", predict(count_fit, exposure_four, type = "response"),
            4 * count_rates$rate)
X_count <- model.matrix(count_fit)
V_count <- solve(crossprod(X_count, X_count * fitted(count_fit)))
check_equal("Poisson information covariance", vcov(count_fit), V_count, tolerance = 1e-4)
# Validate the stored last-iteration covariance separately at the stricter reporting tolerance.
count_working_covariance <- solve(crossprod(X_count, X_count * weights(count_fit, type = "working")))
check_equal("Poisson native working-weight covariance", vcov(count_fit), count_working_covariance)
V_count <- vcov(count_fit)
count_table <- documented_output(parameters::model_parameters(
  count_fit,
  exponentiate = TRUE,
  ci_method = "normal"
))
check_equal("Poisson transformed uncertainty",
            c(count_table$Coefficient, count_table$SE),
            c(exp(coef(count_fit)), exp(coef(count_fit)) * sqrt(diag(V_count))))
count_half_width <- qnorm(0.975) * sqrt(diag(V_count))
check_equal("Poisson rate-ratio Wald intervals",
            c(count_table$CI_low, count_table$CI_high),
            c(exp(coef(count_fit) - count_half_width), exp(coef(count_fit) + count_half_width)))
check_equal("Poisson dispersion matches the Pearson statistic per residual df",
            documented_output(performance::check_overdispersion(count_fit))$dispersion_ratio,
            sum(residuals(count_fit, type = "pearson")^2) / df.residual(count_fit))
quasi_phi_final <- sum(residuals(count_quasi_fit, type = "pearson")^2) / df.residual(count_quasi_fit)
quasi_phi <- sum(weights(count_quasi_fit, type = "working") *
                   residuals(count_quasi_fit, type = "working")^2) / df.residual(count_quasi_fit)
check_equal("quasi-Poisson dispersion and IRLS tolerance", quasi_phi, quasi_phi_final, tolerance = 1e-4)
check_equal("quasi-Poisson same mean and scaled covariance",
            c(coef(count_quasi_fit), vcov(count_quasi_fit)),
            c(coef(count_fit),
              solve(crossprod(X_count, X_count * weights(count_quasi_fit, type = "working"))) * quasi_phi))
quasi_table <- documented_output(parameters::model_parameters(
  count_quasi_fit,
  exponentiate = TRUE,
  ci_method = "residual"
))
check_equal("quasi-Poisson residual-df intervals",
            c(quasi_table$CI_low, quasi_table$CI_high),
            c(exp(coef(count_quasi_fit) - qt(0.975, df.residual(count_quasi_fit)) *
                    sqrt(diag(vcov(count_quasi_fit)))),
              exp(coef(count_quasi_fit) + qt(0.975, df.residual(count_quasi_fit)) *
                    sqrt(diag(vcov(count_quasi_fit))))))
check_true("quasi-likelihood has no ordinary AIC", is.na(AIC(count_quasi_fit)))

# Survey Taylor variance for observed outcomes retains zero-domain PSUs.
domain_counts <- documented_output(
  model.frame(domain_design) |>
    summarise(
      n_eligible = n(),
      n_observed = sum(observed_score),
      n_missing = n_eligible - n_observed
    )
)
check_equal("known unweighted domain counts", unlist(domain_counts), c(12, 10, 2))
psu_support <- documented_output(
  survey_data |>
    mutate(observed = domain & !is.na(score_observed)) |>
    summarise(
      sampled_psus = n_distinct(psu),
      eligible_psus = n_distinct(psu[domain]),
      observed_psus = n_distinct(psu[observed]),
      .by = stratum
    )
)
check_equal("PSU support by stratum before and after score nonresponse",
            unlist(psu_support[c("sampled_psus", "eligible_psus", "observed_psus")]),
            c(4, 4, 3, 3, 3, 3))
domain_totals <- documented_output(svytotal(~eligible + event + observed_score, domain_design))
check_equal("domain population totals", coef(domain_totals), c(30, 10, 25))
# Only the synthetic fixture has the values hidden by nonresponse. Use them
# as a counterfactual to detect accidental changes to the target population.
complete_score_mean <- svymean(~score, domain_design)
complete_score_replicates <- survey_design |>
  as.svrepdesign(type = "JKn", mse = TRUE) |>
  subset(domain)
complete_score_jkn <- svymean(~score, complete_score_replicates)
check_equal("full synthetic domain has a distinct mean and uncertainty",
            c(coef(complete_score_mean), coef(complete_score_jkn),
              SE(complete_score_mean), SE(complete_score_jkn)),
            c(14.8, 14.8, 1.4151351, 1.4939726), tolerance = 1e-7)
observed_domain <- filter(survey_data, domain, !is.na(score_observed))
domain_weight <- sum(observed_domain$weight)
domain_ratio <- weighted.mean(observed_domain$score_observed, observed_domain$weight)
psu_influence <- survey_data |>
  mutate(u = if_else(
    domain & !is.na(score_observed),
    weight * (score_observed - domain_ratio) / domain_weight,
    0
  )) |>
  group_by(stratum, psu) |>
  summarise(u = sum(u), .groups = "drop")
stratum_variances <- psu_influence |>
  group_by(stratum) |>
  summarise(variance = n() / (n() - 1) * sum((u - mean(u))^2), .groups = "drop")
domain_variance <- sum(stratum_variances$variance)
check_equal("domain observed-score mean, weight, and Taylor variance",
            c(coef(domain_observed_mean), domain_weight, vcov(domain_observed_mean)),
            c(13.7, 25, domain_variance))
check_equal("domain score mean matches the explicit ratio", coef(domain_observed_mean), domain_ratio)
domain_mean_ci <- documented_output(confint(domain_observed_mean, df = degf(domain_observed_design)))
check_equal("domain t interval with observed-outcome design df",
            as.numeric(domain_mean_ci),
            domain_ratio + c(-1, 1) * qt(0.975, degf(domain_observed_design)) * sqrt(domain_variance))
domain_proportion <- documented_output(svyciprop(~event, domain_design))
check_equal("domain proportion", as.numeric(coef(domain_proportion)), 1 / 3)
event_intercept <- svyglm(event ~ 1, design = domain_design, family = quasibinomial())
event_half_width <- qt(0.975, degf(domain_design)) *
  sqrt(vcov(event_intercept)["(Intercept)", "(Intercept)"])
check_equal("domain proportion uses design-df logit interval",
            as.numeric(confint(domain_proportion)),
            plogis(coef(event_intercept)[["(Intercept)"]] + c(-1, 1) * event_half_width))
stratum_means <- documented_output(svyby(~score_observed, ~stratum, survey_design, svymean, na.rm = TRUE))
stratum_ratios <- survey_data |>
  filter(!is.na(score_observed)) |>
  summarise(mean = weighted.mean(score_observed, weight), .by = stratum)
check_equal("stratum means use observed outcomes", stratum_means$score_observed, stratum_ratios$mean)
missing_psu_scores <- update(survey_design, score_observed = if_else(psu == 3, NA_real_, score_observed))
missing_psu_domain <- subset(missing_psu_scores, domain & !is.na(score_observed))
check_equal("domain complete-outcome df falls when PSUs lose all observed scores",
            c(degf(subset(missing_psu_scores, domain)), degf(missing_psu_domain)),
            c(4, 2))
# Rebuild only as an intentional negative control.
filtered_design <- survey::svydesign(
  ids = ~psu, strata = ~stratum, weights = ~weight,
  data = observed_domain, nest = TRUE
)
filtered_mean <- survey::svymean(~score_observed, filtered_design)
check_equal("filtered negative control preserves only the point", coef(filtered_mean), coef(domain_observed_mean))
check_true("filtered rebuilding changes domain variance",
           abs(drop(vcov(filtered_mean) - vcov(domain_observed_mean))) > 1e-4)

# Direct replicate formula, with the documented mse=TRUE centering.
rep_weights <- weights(domain_replicates, type = "analysis")
rep_scores <- model.frame(domain_replicates)$score_observed
rep_values <- colSums(rep_weights * rep_scores) / colSums(rep_weights)
# The parent design has four PSUs per stratum and no finite population correction.
rep_variance <- (3 / 4) * sum((rep_values - domain_ratio)^2)
check_equal("JKn point and replicate variance",
            c(coef(domain_replicate_mean), vcov(domain_replicate_mean)),
            c(domain_ratio, rep_variance))
jkn_ci <- documented_output(confint(domain_replicate_mean, df = degf(domain_replicates)))
check_equal("JKn interval uses replicate design df", as.numeric(jkn_ci),
            domain_ratio + c(-1, 1) * qt(0.975, degf(domain_replicates)) * sqrt(rep_variance))
check_true("nonlinear JKn and Taylor variance need not match",
           abs(rep_variance - domain_variance) > 1e-4)

# Design-based linear covariance calculated from PSU score totals.
X_svy <- model.matrix(survey_linear_fit)
w_svy <- survey_data$weight
bread_svy <- solve(crossprod(X_svy, X_svy * w_svy))
score_svy <- X_svy * (w_svy * residuals(survey_linear_fit, type = "response"))
cluster_scores <- rowsum(score_svy, interaction(survey_data$stratum, survey_data$psu))
cluster_strata <- sub("\\..*$", "", rownames(cluster_scores))
meat_svy <- matrix(0, ncol(X_svy), ncol(X_svy))
for (stratum in unique(cluster_strata)) {
  scores_h <- cluster_scores[cluster_strata == stratum, , drop = FALSE]
  centered_h <- sweep(scores_h, 2, colMeans(scores_h))
  meat_svy <- meat_svy + nrow(scores_h) / (nrow(scores_h) - 1) * crossprod(centered_h)
}
V_svy <- bread_svy %*% meat_svy %*% bread_svy
check_equal("survey linear PSU covariance", vcov(survey_linear_fit), V_svy)
check_equal("survey linear model sample", documented_output(nobs(survey_linear_fit)), 32)
survey_table <- documented_output(parameters::model_parameters(survey_linear_fit))
check_equal("survey linear extractor estimate SE df",
            c(survey_table$Coefficient, survey_table$SE, survey_table$df_error),
            c(coef(survey_linear_fit), sqrt(diag(V_svy)), rep(5, 2)))
check_equal("survey linear extraction CI and p",
            c(survey_table$CI_low, survey_table$CI_high, survey_table$p),
            c(survey_linear_ci[, "2.5 %"], survey_linear_ci[, "97.5 %"],
              coef(summary(survey_linear_fit))[, "Pr(>|t|)"]))
naive_fit <- stats::lm(score ~ x, data = survey_data, weights = weight)
check_equal("weighted lm can agree in coefficients", coef(naive_fit), coef(survey_linear_fit))
check_true("weighted lm does not reproduce design SE or df",
           abs(vcov(naive_fit)["x", "x"] - V_svy["x", "x"]) > 1e-4 &&
             df.residual(naive_fit) != df.residual(survey_linear_fit))
survey_bin_table <- documented_output(parameters::model_parameters(survey_binary_fit, exponentiate = TRUE))
check_equal("survey binary extractor odds and CI",
            c(survey_bin_table$Coefficient, survey_bin_table$CI_low, survey_bin_table$CI_high),
            c(survey_binary_odds[, "estimate"], survey_binary_odds[, "2.5 %"], survey_binary_odds[, "97.5 %"]))
check_equal("survey binary extractor transformed SE df and p",
            c(survey_bin_table$SE, survey_bin_table$df_error, survey_bin_table$p),
            c(exp(coef(survey_binary_fit)) * sqrt(diag(vcov(survey_binary_fit))),
              rep(df.residual(survey_binary_fit), 2), coef(summary(survey_binary_fit))[, "Pr(>|t|)"]))

ordinal_table <- documented_output(parameters::model_parameters(satisfaction, ci_method = "wald"))
ordinal_native <- coef(summary(satisfaction))[ordinal_table$Parameter, ]
check_true("ordinal thresholds remain distinct from location coefficients",
           identical(ordinal_table$Parameter[ordinal_table$Component == "intercept"],
                     names(satisfaction$alpha)) && all(diff(satisfaction$alpha) > 0))
check_equal("ordinal coefficients and Wald intervals agree with the native covariance",
            c(ordinal_table$Coefficient, ordinal_table$CI_low, ordinal_table$CI_high),
            c(ordinal_native[, "Estimate"],
              ordinal_native[, "Estimate"] - qnorm(0.975) * ordinal_native[, "Std. Error"],
              ordinal_native[, "Estimate"] + qnorm(0.975) * ordinal_native[, "Std. Error"]))
nominal_table <- documented_output(parameters::model_parameters(department, ci_method = "normal"))
nominal_native <- summary(department)
nominal_index <- cbind(nominal_table$Response, nominal_table$Parameter)
check_true("multinomial reports label every nonreference category",
           identical(unique(nominal_table$Response), levels(applications$Dept)[-1L]))
check_equal("multinomial category coefficients and SEs agree with the native summary",
            c(nominal_table$Coefficient, nominal_table$SE),
            c(nominal_native$coefficients[nominal_index], nominal_native$standard.errors[nominal_index]))
nominal_probabilities <- documented_output(
  predict(department, tibble::tibble(Gender = c("Male", "Female")), type = "probs")
)
observed_probabilities <- prop.table(margin.table(UCBAdmissions, c(2, 3)), 1)
check_true("multinomial category probabilities recover observed application proportions",
           identical(colnames(nominal_probabilities), colnames(observed_probabilities)) &&
             max(abs(nominal_probabilities - observed_probabilities)) < 1e-4)

# Check plot data construction; this is not rendered appearance/host validation.
plots <- Filter(function(result) inherits(result, "ggplot"), documented_outputs)
check_equal("all documented figures return plot objects", length(plots), 7)
for (plot in plots) {
  check_true("ggplot layers build", is.data.frame(ggplot2::layer_data(plot)))
}
# Rebuild the adjusted contrasts from the model matrix, including covariance.
mix_weights <- prop.table(table(model.frame(cohort_fit)$cohort))
check_equal("cohort shares in fitted rows", as.numeric(mix_weights), c(.75, .25))
cohort_L <- rbind(c(0, 0, 1, 0, 0), c(0, 0, 1, 0, 1), c(0, 0, 1, 0, .25))
cohort_effect <- drop(cohort_L %*% coef(cohort_fit))
cohort_se <- sqrt(diag(cohort_L %*% vcov(cohort_fit) %*% t(cohort_L)))
cohort_margin <- qt(.975, df.residual(cohort_fit)) * cohort_se
check_equal("adjusted means in the observed mix", confint(observed_mix)$emmean, c(50.75, 54.75))
check_equal("equal cohort contrast", documented_output(
  confint(contrast(balanced, "trt.vs.ctrl", ref = "Control"))
)$estimate, 6)
check_equal("conditional and analyzed mix contrasts", cohort_effect, c(2, 10, 4))
cohort_plots <- Filter(function(plot) identical(plot$data, cohort_display), plots)
stopifnot(length(cohort_plots) == 1L)
marks <- ggplot2::layer_data(cohort_plots[[1]], i = 2)
check_true("cohort labels stay with the plotted contrasts",
           identical(as.character(cohort_display$cohort),
                     c("Early", "Late", "Analyzed mix (75% Early)")) &&
             all(cohort_display$contrast == "Program - Control") &&
             identical(as.numeric(marks$y), c(2, 3, 1)))
check_equal("cohort points and pointwise t limits",
            c(marks$x, marks$xmin, marks$xmax),
            c(cohort_effect, cohort_effect - cohort_margin, cohort_effect + cohort_margin))
slope_plots <- Filter(function(plot) {
  identical(ggplot2::get_labs(plot)$y, "Score change per baseline unit")
}, plots)
stopifnot(length(slope_plots) == 1L)
# The second layer is the point and interval above the zero reference line.
slope_plot_intervals <- ggplot2::layer_data(slope_plots[[1L]], i = 2L)
check_equal("conditional slope plot reproduces the table and intervals",
            c(slope_plot_intervals$y, slope_plot_intervals$ymin, slope_plot_intervals$ymax),
            c(linear_slope_table$baseline.trend, linear_slope_table$lower.CL,
              linear_slope_table$upper.CL))
probability_plots <- Filter(function(plot) {
  identical(ggplot2::get_labs(plot)$y, "Event probability")
}, plots)
stopifnot(length(probability_plots) == 1L)
probability_layers <- ggplot2::ggplot_build(probability_plots[[1L]])$data
probability_intervals <- Filter(function(layer) {
  all(c("y", "ymin", "ymax") %in% names(layer))
}, probability_layers)
stopifnot(length(probability_intervals) == 1L)
probability_intervals <- probability_intervals[[1L]]
check_equal("editable emmeans figure reproduces response probabilities and intervals",
            c(probability_intervals$y, probability_intervals$ymin, probability_intervals$ymax),
            c(binary_predictions$prob, binary_predictions$asymp.LCL, binary_predictions$asymp.UCL))
cat("\n", checks, "substantive numerical/plot checks passed.\n")
print(c(
  welch_difference = welch_table$estimate,
  welch_se = welch_se,
  logistic_or = exp(coef(binary_fit)[["groupProgram"]]),
  probability_difference = binary_risk_table$estimate,
  domain_mean = coef(domain_observed_mean),
  domain_se = survey::SE(domain_observed_mean),
  domain_jkn_se = survey::SE(domain_replicate_mean),
  survey_slope_se = sqrt(V_svy["x", "x"]),
  naive_weighted_slope_se = sqrt(vcov(naive_fit)["x", "x"])
))
