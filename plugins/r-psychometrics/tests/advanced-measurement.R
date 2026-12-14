# Run from the repository root with Rscript --vanilla.
args <- commandArgs(trailingOnly = TRUE)
root <- if (length(args)) args[[1]] else "plugins/r-psychometrics"
source(file.path(root, "tests/reference-code.R"))
examples <- function(skill, file, section = NULL) {
  code <- reference_code(file.path(root, "skills", skill, "references", file), section)
  for (expr in parse(text = code)) {
    value <- eval(expr, envir = globalenv())
    if (is.call(expr) && deparse1(expr[[1]]) == "semTools::compRelSEM") omega <<- value
    if (is.call(expr) && deparse1(expr[[1]]) == "DIF") joint <<- value
  }
  value
}
near <- function(x, y) stopifnot(isTRUE(all.equal(as.numeric(x), as.numeric(y), tolerance = 1e-6)))
cfa_skill <- "r-cfa-sem"
for (section in c("General and specific factors", "Ordered bifactor indicators", "Four hierarchical domains", "Exploratory predictors")) {
  invisible(examples(cfa_skill, "example-data.md", section))
}
invisible(examples(cfa_skill, "general-factors.md"))
invisible(examples(cfa_skill, "structural-esem.md"))
for (fit in list(fit_bi, fit_ordered_bi, fit_reference, fit_higher, fit_esem, fit_target)) {
  pt <- parTable(fit)
  stopifnot(lavInspect(fit, "converged"), lavInspect(fit, "post.check"),
            all(is.finite(pt$se[pt$free > 0])))
}
L <- lavInspect(fit_bi, "std")$lambda
near(lavInspect(fit_bi, "cov.lv"), diag(5))
observed_cor <- cov2cor(fitted(fit_bi)$cov)
denom <- sum(observed_cor)
expected_indices <- c(ECV.g = sum(L[, "g"]^2) / sum(L^2), PUC = .8,
                      Omega.g = sum(colSums(L)^2) / denom, OmegaH.g = sum(L[, "g"])^2 / denom)
near(indices$ModelLevelIndices[names(expected_indices)], expected_indices)
items_a <- paste0("a", 1:4)
near(indices$FactorLevelIndices["A", "OmegaH"],
     sum(L[, "A"])^2 / sum(observed_cor[items_a, items_a]))
est <- lavInspect(fit_higher, "est")
paths <- est$lambda %*% est$beta[, "g"]
near(omega, sum(paths)^2 * est$psi["g", "g"] / sum(fitted(fit_higher)$cov))
ref <- lavInspect(fit_reference, "cov.lv")
near(ref["ref", c("B", "C", "D")], rep(0, 3))
stopifnot(ref["B", "C"] > .1)
rot <- lavInspect(fit_esem, "est")
predictors <- c("F1", "F2")
axis <- predictors[apply(abs(rot$lambda[c("a1", "b1"), predictors]), 1, which.max)]
direction <- sign(diag(rot$lambda[c("a1", "b1"), axis]))
stopifnot(length(unique(axis)) == 2,
          all(abs(rot$beta["y", axis] * direction - c(.45, -.3)) < .1),
          rot$lambda["b3", axis[1]] * direction[1] > .1)
cat("PASS bifactor, S-1, second order, omega and structural ESEM\n")

item_skill <- "r-item-and-reliability-analysis"
invisible(examples(item_skill, "example-data.md", "Two groups for DIF"))
gap <- examples(item_skill, "anchored-dif.md")
pars <- coef(model, simplify = TRUE)
near(pars$R$items[anchors, ], pars$F$items[anchors, ])
near(joint$adj_p, p.adjust(joint$p, method = "holm"))
stopifnot(extract.mirt(model, "converged"), all(joint$converged),
          setequal(rownames(joint), c("i6", "i7", "i8")),
          all(joint$df == 2), all(joint[c("i7", "i8"), "adj_p"] < .001),
          all(gap < -.1), pars$F$means > .2,
          pars$F$items["i8", "a1"] > pars$R$items["i8", "a1"] + .5)
near(gap, probtrace(item_f, theta)[, 2] - probtrace(item_r, theta)[, 2])
cat("PASS anchored 2PL DIF and probability contrast\n")

stopifnot(length(lavInspect(fit_ordered_bi, "ordered")) == 16,
          length(lavInspect(fit_ordered_bi, "th")) == 48,
          is.finite(fitMeasures(fit_ordered_bi, "cfi.scaled")))
ordinal <- ordered_indices$ModelLevelIndices
stopifnot(ordinal["Omega.g"] > ordinal["OmegaH.g"], ordinal["OmegaH.g"] > .5)
near(fitted(fit_target)$cov, fitted(fit_esem)$cov)
stopifnot(abs(lavInspect(fit_target, "est")$lambda["b3", "F1"]) > .1)
cat("PASS ordinal bifactor and partial-target ESEM\n")
