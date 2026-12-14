---
name: r-measurement-invariance
description: Assess standard measurement invariance across independent groups in R using multigroup CFA with lavaan and semTools, for continuous or ordered indicators. Use for configural, loading, threshold, intercept, residual or partial invariance and for deciding whether latent group comparisons are supported.
---

# Measurement Invariance Across Groups

Define the intended comparison before imposing constraints. Check that the construct, item wording, scoring direction and category meanings are comparable. Confirm independent groups, group labels and reference order, sample and missingness by group, and within-group coverage of each ordered category. Establish an admissible, substantively plausible configural model before interpreting equality tests.

- For continuous indicators, use [continuous invariance](references/continuous.md) for native lavaan syntax and configural, loading, intercept and residual comparisons.
- For ordered indicators, use [ordinal invariance](references/ordinal.md) for latent-response identification, semTools syntax and WLSMV comparisons. The number of supported categories changes which hypotheses can be tested.
- For a lost category or identification change, check [group support and constraints](references/diagnostics.md#check-inputs-and-constraints). Before releasing a constraint, check [remaining anchors](references/diagnostics.md#justify-a-partial-model). Use compatible, nested fits on the same observations and sample statistics with the estimator-appropriate difference test. Treat changes in fit indices as descriptive evidence alongside the test, local misfit and substantive consequences.

Establish a common factor unit for comparisons that depend on the latent scale. Establish a defensible origin as well before estimating latent mean differences. Release only named constraints with a substantive rationale, preserve identified anchors, and check sensitivity of the intended group contrast. Report which parameters and groups remain comparable and which comparisons lack support.

Plot supported group contrasts with their own intervals on the identified common scale. For partial invariance, show how the contrast changes under defensible anchor choices. If a common origin lacks support, show local parameter discrepancies under stated identification assumptions and withhold latent mean rankings. Use `r-research-visualization` when available. For a table of invariance stages, use `r-statistical-tables` with stage-specific constraints, group sizes, the chosen fit-index family and the adjusted difference-test results from `lavTestLRT()`.

Keep syntax, native fits and their summaries adjacent. Preserve targeted diagnostics and report the group sample, estimator, identification, tested constraints, uncertainty and comparison results. Use the linked synthetic setup for standalone reproduction. This workflow covers single-level independent-group CFA. Repeated measures, survey or multilevel designs, and alignment require separate methods. For fixed-anchor two-group 2PL DIF consult `r-item-and-reliability-analysis`.
