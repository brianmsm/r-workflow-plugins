# Anchored two-group DIF

Use the [binary fixture](example-data.md#two-groups-for-dif) with mirt or equivalent complete 0/1 items and an aligned group factor (R first). Check category counts by group, common trait support, dimensionality, local dependence and item fit in both groups. A marginal difference can reflect group impact even with identical conditional response curves.

## Establish a shared scale

Use external evidence and content coverage to defend invariant anchor slopes and intercepts across the trait range. Here i1–i5 are known anchors. R has mean zero and variance one. Estimate both moments for F. Without defensible anchors, treat the scale and findings as provisional. For empirical [anchor selection](https://doi.org/10.1177/0146621607314044), prespecify removal or addition rules and stopping criteria, refit after each change, record the sequence and validate separately. Recheck findings with plausible alternate anchors. Contamination can create or mask DIF.

```r
anchors <- c("i1", "i2", "i3", "i4", "i5")
model <- multipleGroup(
  answers,
  1,
  group = group,
  itemtype = "2PL",
  invariance = c(anchors, "free_means", "free_var"),
  verbose = FALSE
)
coef(model, simplify = TRUE)
```

## Test and quantify

After checking convergence and the fitted anchors, [DIF](https://philchalmers.github.io/mirt/docs/reference/DIF.html) adds equality constraints on both parameters for one free candidate at a time. Holm adjustment covers these three joint likelihood-ratio tests. Check each refit and reject failed comparisons.

```r
DIF(
  model,
  c("a1", "d"),
  scheme = "add",
  items2test = c("i6", "i7", "i8"),
  p.adjust = "holm"
)
```

A joint signal does not distinguish uniform from nonuniform DIF. In a 2PL, equal slopes with different intercepts imply uniform DIF on the logit scale. Different slopes change the contrast with ability. Plan nested slope and then common-slope intercept tests separately if needed, accounting for multiplicity. Here inspect the focal-minus-reference probability gap at common trait values for item 7.

```r
theta <- matrix(c(-1, 0, 1))
item_r <- extract.item(model, "i7", group = "R")
item_f <- extract.item(model, "i7", group = "F")
expected.item(item_f, theta) - expected.item(item_r, theta)
```

For 0/1 items the expected score equals the probability of response 1. [mirt expected item score](https://philchalmers.github.io/mirt/reference/expected.item.html)

For a graph of the fitted category probabilities by group, use `itemplot(model, "i7", type = "trace", theta_lim = c(-3, 3))` on this fixture. Use a range supported by both groups in an application. Check the `trellis` object and legend for group and category labels, and keep the probability scale on 0–1. For a figure of the probability gap itself, use the focal-minus-reference contrast above over a supported trait grid and include a zero reference. Report its uncertainty only when estimated for the contrast itself. [mirt item plots](https://philchalmers.github.io/mirt/docs/reference/itemplot.html).

Item 6 is invariant by construction yet can flag even after adjustment. Report the family, group sizes, anchor sensitivity, effect direction and magnitude across supported ability, uncertainty and likely total-score impact. Require substantive review before attributing bias or changing scoring.
