# Changelog

## [Unreleased]

## [0.2.1] - 2026-12-17

### Changed

- Bring the shared guidance on checks in research scripts into regression and mixed-model workflows.
- Connect model targets to interpretation and figures, including a checked unequal-cohort marginal means example. Respect project choices for table preparation.

## [0.2.0] - 2026-12-14

### Changed

- Keep the null-model ICC distinct from adjusted variance summaries and distinguish cluster-specific predictions from population averages. Clarify scales and uncertainty for interactions and rate models.
- Check incomplete auxiliary predictors and the effective sample and contrasts before pooling. Use supported mixed-model diagnostics.
- Add single-level multiple imputation, Gaussian and binary mixed models, ordinal and multinomial regression.
- Use supported package outputs for mixed-model ICCs and odds ratios, pooled linear contrasts, and editable response-scale marginal-mean figures. Verify the reported estimates and intervals against native results and independent calculations.

## [0.1.4] - 2026-12-12

### Changed

- Show estimates and fit directly in descriptive, regression and survey examples. Retain the expected cell counts, sample support and model diagnostics behind analytical choices.
- Use named reference levels for adjusted contrasts and use the fitted models' supported intervals for displayed probabilities, odds and rates.
- Compare Taylor and jackknife estimation of the same observed-score domain mean and use the degrees of freedom of the corresponding outcome-specific designs. Report unweighted counts and weighted totals distinctly.
- Explain sparse-table warnings and distinguish evidence of association from its magnitude.

## [0.1.3] - 2026-11-29

### Changed

- Matched signed contrast weights to the group labels in the fitted grid so reversing the factor order preserves the reported direction.
- Linked to optional synthetic inputs from the ordinary regression and survey examples so the analysis references can start with the prepared data.

## [0.1.2] - 2026-11-28

### Changed
- Clarified how to specify and interpret observed moderation using conditional effects and uncertainty on the target scale.

### Fixed
- Kept declared empty and all-missing groups visible in the summary example, with separate denominators and unavailable statistics.

## [0.1.1] - 2026-11-21

### Changed
- Preferred concise native, `parameters`, `performance` and suitable `gtsummary` reporting to equivalent custom extraction, preserving native inspections when they serve a distinct purpose.
- Required compatibility with model class, interval method, coefficient scale and design-based survey inference; recorded prospective behavior cases separately from executed evidence.

### Verification
- Existing executable validation suite rerun successfully: 62 numerical/plot checks passed. Prospective behavioral cases remain unexecuted.

## [0.1.0] - 2026-10-29

### Added

- Three task-focused skills for descriptive/comparative, ordinary regression and complex-survey analysis.
- Six conditional references with new synthetic, researcher-editable R examples and primary methodological/API sources.
- Explicit denominator, coefficient/contrast scale, covariance, interval and survey-domain guidance.
- Developer numerical checks against native calculations and independently calculated quantities; bounded independent review and agent evidence recorded in the validation document.
- Concrete second-stage procedures and validation gates for ordinary missing-data inference and basic mixed models, without placeholder implementations.
- Repository-compatible Codex, Claude and Antigravity manifests at `0.1.0`.

### Release hardening

- Clarify implemented regression families, aligned numerical comparisons, HC3 interpretation, survey standard-error extraction and domain degrees of freedom.
- Add the native Antigravity adapter and standalone-safe evidence links.
