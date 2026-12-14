---
name: r-synthetic-data
description: "Use when creating or checking synthetic R data for teaching, demonstrations, exercises, or known-truth fixtures. Specify and verify distributions, effects, dependence, measurement structure, missingness, and deliberately controlled sample properties."
---

# R Synthetic Data

## Specify What the Data Must Show

- Identify the exercise or acceptance criterion, the observational unit, the unit of assignment, and the intended analysis. Write down required types, levels, ranges, sample or group sizes, relationships, and any deliberate data defects.
- Distinguish population parameters from properties required in the delivered file. Ordinary random draws fluctuate around their population targets. Use fixed counts or exact empirical moments only when the exercise requires them and the constraints are feasible. State which properties are controlled and which are realized.
- Generate relationships through a joint model or visible conditional equations. Set intercepts, residual scales, group proportions, and effect sizes on interpretable scales. Generate clusters, repeated observations, or items from shared person/cluster quantities when the exercise depends on dependence.
- Set one reproducible seed. Use a seed search or rejection rule only when the exercise explicitly requires a realized feature. Record the selection rule and label inference on the selected example accordingly. Use ordinary independent draws when estimating operating characteristics.

## Generate and Verify

For classroom data use the [mixed-type example](references/worked-generators.md#mixed-type-teaching-data). For a specified covariance check [random versus exact moments](references/worked-generators.md#random-versus-exact-moments). For ordinal categories see [thresholding indicators](references/worked-generators.md#continuous-and-ordinal-indicators-from-one-factor).

- Verify prerequisites before generating. Check attainable counts/moments, covariance feasibility, positive residual variances, and meaningful threshold order. Define latent scale and identification and distinguish underlying-response from observed ordinal correlations.
- Apply transformations and missingness on the intended scale and document their mechanisms. Rounding, bounding, dichotomization, thresholds, missingness, and selection can change observed effects and associations. Inspect the final data using the actual analysis and relevant denominators.
- Deliver the requested synthetic dataset and an editable generator or reproducibility record. Keep the assumptions and checks beside the code. Verify that the final file preserves types, levels, missing values, and keys when read back, if export was requested. Mark synthetic data clearly and distinguish modeled targets from observed values. For a requested recovery plot, compare realized values with targets on the same scale and flag constraints imposed by construction. A single realization cannot establish repeated-sampling bias.

For repeated-sampling evaluation use the simulation design and execution skills. For a required sample size or a detection criterion use the power analysis skill. Use domain guidance for model identification and interpretation. Generating new data from a specification is different from transforming private records or establishing disclosure protection.
