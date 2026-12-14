---
name: r-irt
description: "Fit and interpret single-group, unidimensional item response theory models in R with mirt. Use for binary Rasch/2PL or ordered graded response and partial-credit models, item and global fit, local dependence, information, and latent scores with uncertainty."
---

# Unidimensional Item Response Theory

1. Establish the item set, intended score use, trait direction, and rationale for a single trait. Use evidence from item content and dimensionality analysis. Examine shared stimuli, wording, and administration features that could make responses dependent after conditioning on the trait.
2. Check one respondent per row and one item per column. Apply documented keying with higher codes in the intended direction, using 0/1 for binary items and consecutive integers from 0 for ordered categories. Tabulate each item with missingness, confirm category meaning and order against the dictionary, and investigate empty or sparse categories and constant items. Preserve missing codes as `NA` after distinguishing omissions, structural skips, and scored incorrect responses. Resolve recodes or exclusions that change score meaning before fitting.
3. For a new calibration, choose the model from the response process and intended parameter interpretation. Read [model fitting and metric](references/models.md) for native `mirt` fits, model comparisons, and identification. Use the user's calibrated data or the linked synthetic preparation for a standalone example.
4. For an existing calibration, go to [information and score uncertainty](references/diagnostics-and-scoring.md#interpret-information-and-score-uncertainty). Distinguish posterior SD from conditional test error. Check [binary](references/diagnostics-and-scoring.md#binary-fit) or [ordered fit](references/diagnostics-and-scoring.md#ordered-fit) as appropriate. Review convergence and parameter plausibility, global and item fit, residual dependence, and information across the target trait range. Treat diagnostics and item content jointly when judging model adequacy. If fit is inadequate for the intended use, defer operational scoring.
5. Report the analysis sample and missingness, response coding, model and metric, estimable diagnostics and their limits, and the scoring method with person-level uncertainty where warranted. Use native `mirt` output. Specify the calibration and units for exported scores.

Show category probability curves to locate response transitions. For precision, plot information or conditional SE from the same calibration across the relevant trait range and identify where precision is weakest. A person’s posterior SD belongs with the score. Use `r-research-visualization` for figure construction when available. For exact item parameters, fit statistics or score exports, use `r-statistical-tables` and label the coefficient parameterization, calibration and source of uncertainty.

Use the item/reliability and EFA skills for their respective measurement questions. For fixed-anchor two-group 2PL DIF see `r-item-and-reliability-analysis`. Linking and equating, multidimensional IRT, CAT, and plausible values require separate methods.
