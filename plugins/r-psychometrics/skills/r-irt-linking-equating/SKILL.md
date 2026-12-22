---
name: r-irt-linking-equating
description: "Assess score comparability across test forms, years or languages and link IRT calibrations in R. Use for common-item or NEAT designs, anchor drift, Stocking-Lord or Haebara linking, fixed or concurrent calibration, concordance and true- or observed-score equating."
---

# IRT linking and score equating

## Decide what the design supports

Start with the intended use, populations, forms and direction of conversion. Check the blueprint, item map, scoring rules and administration records against the actual responses or calibrations. Identify what connects the samples (common people, equivalent groups or common items). In nonequivalent groups with an anchor test (NEAT), a raw mean difference mixes group and form effects.

- With only similar domains or aggregate reports, describe comparable indicators after checking units, coding, denominators, coverage and sampling weights. Without a defensible bridge, withhold a conversion. Separate cross-sectional differences from individual change.
- Use **linking** for a shared metric. A **concordance** can describe a population-specific correspondence between related tests when the design supports it.
- Reserve **equating** as a claim of interchangeability for forms with the same construct and comparable specifications and precision. Check symmetry, stability across relevant populations and whether examinees at the same ability are disadvantaged by the form they receive. A fitted conversion alone establishes none of these. [ETS on population shifts and anchors](https://www.ets.org/Media/Research/pdf/RM-16-05.pdf)

## Defend the common items

Match unique IDs across forms using a reviewed crosswalk. Record the source columns, wording, translation, administration, key, categories, direction, missing codes and anchor decision. Treat direct matches as candidates. Require evidence for edited items and reject matches based only on shared topics or aggregate scores. Separate items used for linking from items contributing to each reported score.

Check content and difficulty coverage, overlapping trait support, dimensionality, local dependence, item fit and precision in each form. Examine DIF or drift against other defensible anchors. A marginal difference can reflect group impact. Inspect signed and absolute response gaps across ability because discrepancies can cancel in the total. Refit with plausible alternative anchor sets and check the effect at reporting cuts. Withhold an anchor-based link if no stable representative set remains.

For single-form diagnostics use `r-irt`. For anchored two-group DIF use `r-item-and-reliability-analysis` when available.

## Choose a route

For separate binary 2PL fits, use [the fitted forms and anchor IDs](references/calibrations.md#separate-calibrations) or equivalent `equateIRT` inputs. Use Stocking-Lord to match anchor test curves. Compare Haebara for item-level discrepancies. Both calls below put **X parameters on Y's metric**.

```r
sl <- equateIRT::direc(
  mods,
  which = c("X", "Y"),
  method = "Stocking-Lord",
  items.select = anchors
)
hb <- equateIRT::direc(
  mods,
  which = c("X", "Y"),
  method = "Haebara",
  items.select = anchors
)
summary(sl)
summary(hb)
sl$commonitem$common.select
```

Verify the selected IDs and parameterization. With the same logistic constant, `theta_Y = A * theta_X + B`, `a_X_on_Y = a_X / A` and `b_X_on_Y = A * b_X + B`. Require a positive slope for aligned traits. Recompute response probabilities before and after transformation at corresponding trait values. For the inverse use `(theta_Y - B) / A`. Never apply A and B directly to raw totals.

- For an existing `plink` analysis, check [anchor positions and base group](references/calibrations.md#position-based-linking).
- For a new shared scale use [concurrent calibration](references/calibrations.md#concurrent-calibration). To preserve bank parameters use [fixed calibration](references/calibrations.md#fixed-bank-parameters).
- For a score table check [IRT conversion direction and population](references/score-conversion.md#irt-score-conversion) or [classical NEAT assumptions](references/score-conversion.md#observed-totals-and-an-internal-anchor).

Report the reference form, direction, anchors and exclusions, metric, supported range, uncertainty and sensitivity to method, anchors and population. Describe the consequence for the intended comparison. Keep linking uncertainty separate from individual score uncertainty.
