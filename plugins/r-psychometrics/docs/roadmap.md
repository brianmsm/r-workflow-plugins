# R Psychometrics Roadmap

## Current scope

- Item distributions, declared keying/scoring, raw and standardized alpha, item-rest diagnostics and bounded bootstrap illustration.
- Conventional CFA-based reliability for a continuous composite and an ordered-category composite, with explicit metric and denominator.
- Continuous common-factor exploration with psych and ordinal WLSMV EFA with lavaan, justified rotation, retention evidence and native diagnostics.
- Continuous ML/MLR CFA, ordinal WLSMV CFA and basic observed/latent SEM.
- Native summaries plus supported psymetrics fit/parameter extraction and descriptive comparisons.
- Same-sample nested comparison examples with estimator-appropriate corrections.
- Synthetic numerical checks, invalid-model/missing-data failure cases and bounded independent behavioral review, documented separately in the validation record.

This initial scope is released, with focused reporting and QA refinements recorded in the [changelog](../CHANGELOG.md). See the [validation record](validation.md) for the evidence and its limits.

## Path diagrams and defined-parameter inference

Path diagrams and inference for defined parameters cover single-level linear examples, including parallel and serial routes, contrasts and observed moderation. See the [validation record](validation.md) for tested estimator, scale and interval combinations. More complex designs require separate checks of their estimands, sampling units and model identification.

## Measurement extensions

See the [source map](../README.md). Maintain invariant and deliberately noninvariant examples, check identification and actual constraints, and verify precision on the calibrated trait scale. The general-factor and ESEM examples have specific scoring and orientation assumptions. Anchored DIF assumes defensible fixed anchors.

The [linking workflow](../skills/r-irt-linking-equating/SKILL.md) covers two forms with common binary items. Maintain the separate, concurrent and fixed-bank 2PL examples, the direction and uncertainty checks for true and observed scores, and the classical internal-anchor comparison. The examples demonstrate calculations. Operational use requires evidence for the intended forms, populations and score decisions.

## Deferred

Longitudinal invariance, automatic DIF anchor selection and purification, logistic DIF, psychometric networks, polytomous or chained linking, multidimensional IRT, CAT and plausible values, mixtures, multilevel SEM, latent interactions, growth models and survey/MI/latent combinations need separate evidence.

## Maintenance

Verify substantive changes with the affected numerical examples and targeted behavioral cases. Sample cross-plugin composition and host discovery when a change affects routing or distribution.
