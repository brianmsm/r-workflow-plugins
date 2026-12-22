# Common-item calibrations

## Two forms

For a standalone example use the simulated 0/1 responses in `equateIRT`. Each form has 20 items. I1–I10 occur on both forms. Reserve I10 as a free comparison item and assume I1–I9 are defensible anchors for this exercise. In a project assign shared column names only after checking the crosswalk. Require each requested anchor exactly once on each form.

```r
data(data2pl, package = "equateIRT")
x <- data2pl[[1]]
y <- data2pl[[2]]
anchors <- paste0("I", 1:9)
```

## Separate calibrations

Use [the two forms](#two-forms) and `mirt` for independent samples. Fit on each form's own standard-normal metric. Request the covariance estimates for linking and score-conversion SEs. Inspect convergence, the information matrix and fit before importing both calibrations.

```r
library(mirt)

fit_x <- mirt(x, 1, itemtype = "2PL", SE = TRUE, verbose = FALSE)
fit_x
fit_y <- mirt(y, 1, itemtype = "2PL", SE = TRUE, verbose = FALSE)
fit_y

mods <- equateIRT::modIRT(
  est.mods = list(fit_x, fit_y),
  names = c("X", "Y"),
  display = FALSE
)
```

Run the [direct links](../SKILL.md#choose-a-route). Compare the transformed and target parameters in `sl$tab`. Inspect the held-out item separately. The fitted link depends on the selected items, quadrature and loss function. When importing conventional 2PL matrices instead of fits, `modIRT()` expects **difficulty then discrimination**, `ltparam = FALSE` and `lparam = FALSE` with covariance in matching order. Overlapping samples or complex sampling require an uncertainty method that respects dependence. [equateIRT manual](https://cran.r-project.org/web/packages/equateIRT/equateIRT.pdf) · [Battauz (2015)](https://www.jstatsoft.org/article/view/v068i07)

## Position-based linking

When maintaining a [plink](https://cran.r-project.org/web/packages/plink/plink.pdf) workflow, use the [separate fits](#separate-calibrations). Match both position vectors to the **same ordered IDs**, even if the columns look aligned. Supply discrimination then difficulty and the logistic constant of the fits. Group 2 is the target here.

```r
library(plink)

px <- coef(fit_x, IRTpars = TRUE, simplify = TRUE)$items[, c("a", "b")]
py <- coef(fit_y, IRTpars = TRUE, simplify = TRUE)$items[, c("a", "b")]
positions <- cbind(match(anchors, rownames(px)), match(anchors, rownames(py)))
pars <- as.irt.pars(
  list(px, py),
  common = positions,
  cat = list(rep(2, nrow(px)), rep(2, nrow(py))),
  poly.mod = list(as.poly.mod(nrow(px)), as.poly.mod(nrow(py))),
  grp.names = c("X", "Y")
)
linked <- plink(pars, rescale = "SL", base.grp = 2, D = 1)
link.con(linked)
```

Check the Stocking-Lord row and transformed parameters from `link.pars(linked)`. Align direction, weights, grid and symmetry before comparing implementations.

## Concurrent calibration

Start with [the two forms](#two-forms). Stack columns by ID, preserving `NA` for unadministered items. In [multipleGroup](https://philchalmers.github.io/mirt/docs/reference/multipleGroup.html), constrain parameters for items absent from one group so those empty cells have no independent parameters. Only the shared anchors provide evidence connecting the groups. Leave I10 free. Set X as reference and estimate Y's mean and variance.

```r
library(mirt)

combined <- dplyr::bind_rows(x, y)
form <- factor(rep(c("X", "Y"), c(nrow(x), nrow(y))), levels = c("X", "Y"))
unique_items <- setdiff(names(combined), intersect(names(x), names(y)))
joint <- multipleGroup(
  combined,
  1,
  group = form,
  itemtype = "2PL",
  invariance = c(unique_items, anchors, "free_means", "free_var"),
  verbose = FALSE
)
joint
coef(joint, simplify = TRUE)
```

Verify the imposed equalities, free item, group order, fitted moments and identification. Avoid interpreting copied parameters for unadministered items as empirical evidence of invariance.

## Fixed bank parameters

Use [fit_x](#separate-calibrations) as the bank and `y` as the new form. Copy the native `a1` and `d` by item ID. With conventional 2PL parameters and `D = 1` the intercept is `d = -a * b`. Free the new population moments so they need not match the bank population.

```r
bank <- coef(fit_x, simplify = TRUE)$items
values <- mirt(y, 1, itemtype = "2PL", pars = "values")
for (p in c("a1", "d")) {
  take <- values$name == p & values$item %in% anchors
  values$value[take] <- bank[values$item[take], p]
  values$est[take] <- FALSE
}
values$est[values$name %in% c("MEAN_1", "COV_11")] <- TRUE

fixed <- mirt(y, 1, itemtype = "2PL", pars = values, verbose = FALSE)
fixed
coef(fixed, simplify = TRUE)
```

Compare every fitted anchor with the bank by name and check the free parameters. Exact agreement is imposed. Evaluate drift separately before fixing. Uncertainty conditional on fixed parameters omits bank estimation error.
