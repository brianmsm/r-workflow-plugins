# Diagnose and interpret invariance models

## Check inputs and constraints

For ordered indicators, review counts on the proposed analysis rows as well as the raw data. Check category meaning and order against the codebook. Sparse cells or empty categories can make thresholds and polychoric correlations unstable or leave different thresholds in different groups. Investigate before fitting. Any defensible pooling of categories must preserve their meaning and use the same rule across groups. The example uses the [synthetic ordinal input](example-data.md).

```r
items <- paste0("y", 1:5)
lapply(ordinal[items], function(item) {
  table(ordinal$group, item, useNA = "ifany")
})
```

For each model, check warnings, convergence, post-checks, extreme estimates and finite SEs for free parameters. Review residuals by group for material local discrepancies when supported. An inadequate configural model undermines the meaning of tighter constraints.

Inspect the parameter table on the fitted scale. For example, after fitting [the four-category threshold model](ordinal.md#four-category-sequence), inspect its thresholds, location and scale parameters. Use the same view to check a partial model. The `free` column distinguishes fixed rows from estimated rows. Equal estimated parameters can have different free indices and share a label or be linked by explicit `==` rows. Check both the estimated values and how they were constrained. For semTools, also inspect the printed syntax and match `c(...)` entries to the actual group order.

```r
lavInspect(ord_thresholds, "group.label")
parTable(ord_thresholds) |>
  dplyr::filter(
    (lhs %in% c("y5", "F") & op %in% c("|", "~1", "~~")) | op == "=="
  ) |>
  dplyr::select(lhs, op, rhs, group, free, label, plabel, est, se)
```

For continuous models, inspect the loading, item intercept, residual variance and factor moment rows in each group. Equality is on the unstandardized model scale, so standardized values can differ even when an equality restriction holds.

## Compare the same models on the same sample

Check group labels/order, indicators, case indices (e.g. `lavInspect(fit, "case.idx")`), group sample statistics and missing-data settings. Verify the added restrictions and the positive df difference. Changes in identification can preserve nesting in the space of implied sample statistics even when the free parameter vectors change. Equal-df reparameterizations offer no difference test. Review warnings even if a comparison table prints.

Use the actual correction reported by `lavTestLRT()`. For the examples, MLR selects a scaled Satorra–Bentler difference test and WLSMV selects the Satorra (2000) scaled-and-shifted difference test. The tests use information beyond the per-model scaled chi-square values. Use the adjusted difference row and report each model's fit from its own fit object. Ordinary likelihood-based AIC/BIC are unavailable with WLSMV. [lavaan difference test documentation](https://cran.r-project.org/web/packages/lavaan/refman/lavaan.html#lavTestLRT)

Report group sizes, estimator/test and parameterization, reference group, missing-data policy, restrictions, fit and adjusted comparison statistics with Δdf. For fit index changes, name the index family (e.g. scaled CFI/RMSEA for WLSMV where available), models and subtraction order. Interpret changes alongside absolute and local fit, sample size and group balance, the affected items, and the magnitude and uncertainty of the target contrast. A small change or nonsignificant test is limited evidence. A significant test warrants quantifying the departure and its consequences. Avoid automatic decisions from universal ΔCFI, ΔRMSEA or ΔSRMR cutoffs. [Chen (2007)](https://doi.org/10.1080/10705510701301834), [Putnick and Bornstein (2016)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5145197/)

## Justify a partial model

- Start from the first problematic restriction on an adequate parent. Use item content, administration or translation evidence and targeted unstandardized discrepancies to select a candidate. `lavTestScore()` can help screen equality constraints or estimate expected parameter changes when supported. Map its constraint rows to `parTable()`, and check the returned test and warnings because robust adjustments used by the fitted model may be unavailable for score tests. Use `modindices()` for fixed parameters such as omitted loadings, and `lavTestScore()` for existing equality constraints. [lavaan modification-indices tutorial](https://lavaan.ugent.be/tutorial/modindices.html)
- Release only the named restriction(s) and verify the resulting syntax, free/fixed rows and remaining anchors. With more than two groups, dropping a constraint with `group.partial` can free the parameter across all groups. Use explicit group labels in the syntax when only a particular group should differ. For ordinal thresholds, the number and identity of anchors can change the identification of item intercepts and residual variances. Releasing a threshold can change more than one printed row.
- Refit the candidate on the same sample and compare it with its parent and the full equality model. Carry justified releases into later stages. When loadings differ, use invariant loadings and their defensible location anchors to identify the factor mean comparison. Several well-functioning anchors per factor make the scale less dependent on a single item. Check that the retained anchors identify the requested contrast under the specific model. If the result depends materially on a particular credible anchor set, report that sensitivity.
- Report which restrictions were prespecified or selected using these data, the item-level changes, and how the estimate and interval for the target contrast changed across plausible models. Validate exploratory releases on new data when possible. With insufficient anchor evidence, bound comparisons to the parameters and groups the fitted model supports. [Byrne, Shavelson, and Muthén (1989)](https://www.statmodel.com/bmuthen/articles/Article_027.pdf), [Putnick and Bornstein (2016)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5145197/)
