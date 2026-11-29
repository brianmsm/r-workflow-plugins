# Changelog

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
