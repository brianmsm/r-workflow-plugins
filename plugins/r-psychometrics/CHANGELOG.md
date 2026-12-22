# Changelog

## [Unreleased]

## [0.4.0] - 2026-12-22

### Added

- Use `r-irt-linking-equating` to decide whether two forms can share an IRT metric or support score conversion. Compare Stocking-Lord and Haebara links, fit concurrent or fixed-bank 2PL models, and check true-score, observed-score and classical NEAT conversions.
- Follow the new cross-form guidance from the IRT and item analysis skills.

### Validation

- On two simulated forms with reordered items, the checks reproduced response probabilities, score direction and conversion results for unequal population weights. These examples assume a defensible anchor set. Interchangeable cut scores require further evidence.

## [0.3.1] - 2026-12-17

### Changed

- Route research scripts for reliability and CFA/SEM to the shared guidance on which checks to show.
- Simplify the ordinary alpha call and distinguish constant items in the scoring sample from restricted responses. Check the coefficient's item set against the declared score.
- Match measurement displays to identification, score definitions and the uncertainty of the reported quantity.

## [0.3.0] - 2026-12-14

### Changed

- Keep scale eligibility, item keying and coefficient samples explicit. Check constant items on the actual estimation rows and test the effect of implicit item deletion.
- Separate indirect-effect inference, measurement checks and the evidence needed to compare models.
- Distinguish a compact fit-index request from a complete model walkthrough.
- Add continuous and ordinal invariance, unidimensional IRT, anchored DIF, general-factor models and structural ESEM.

## [0.2.2] - 2026-12-12

- Keep each CFA specification, fit and summary together. Use supported psymetrics comparisons and document when to inspect individual residuals or other model diagnostics.
- Present defined effects with their fits and separate optional inference comparisons and bootstrap checks. Use the verified lavaan correction for nested comparisons.
- Simplify EFA and item summaries while preserving retention decisions, identification choices and interpretable diagnostics.
- Assess model support before presenting reliability directly. Distinguish score scale from variance denominator and reproduce the example alpha interval with a serial bootstrap.

## [0.2.1] - 2026-11-29

### Changed

- Started worked examples from declared analysis inputs and moved synthetic data preparation to linked references. The numerical suites run the linked preparation and the analysis blocks.

## [0.2.0] - 2026-11-28

### Added
- Extended single-level path workflows to multiple indirect routes, contrasts and conditional effects with delta, Monte Carlo and bootstrap inference. Documented estimation, test, interval and reporting choices separately.
- Added diagram guidance for CFA and basic SEM, including mediation layouts and checks against the model specification.

## [0.1.1] - 2026-11-21

### Changed
- Preferred native `lavaan` summaries for inspection and `psymetrics` fit/estimate tables for focused reporting and supported descriptive CFA/SEM comparisons.
- Kept descriptive table comparisons distinct from inferential difference tests and separated agent-side checks from displayed student/report outputs.
- Preserved WLSMV index-family and uncertainty distinctions; recorded prospective behavior cases separately from executed evidence.

### Verification
- Synthetic method suite and independent ordinal suite rerun successfully, including 6/6 targeted ordinal checks. Prospective behavioral cases remain unexecuted.

## [0.1.0] - 2026-10-29

### Added

- Initial item/reliability, exploratory factor analysis and conventional CFA/basic SEM skills.
- Eight on-demand method references with new synthetic examples and primary sources.
- Explicit ordinal WLSMV EFA and the intentional scaled-fit reporting default.
- Native lavaan summaries and class-bounded psymetrics fit/parameter reporting and comparisons.
- Synthetic verification of documented code, native numerical quantities and substantive failure signals, plus an independently designed ordinal check.
- Bounded fresh behavioral review and explicit incomplete-ordinal-data decision boundaries.
- Scope, second-delivery boundaries and an integration handoff.

### Limits

- First release covers only the initial three skills; advanced methods remain out of scope.
- Invariance and basic IRT remain a second delivery; advanced psychometric methods remain deferred.
- psymetrics covariance labeling is documented under existing issue #55; no package source changes.

### Release hardening

- Use native parameter-table fields for unavailable-SE diagnostics; clarify threshold/df behavior and contextual EFA retention evidence; inspect invalid responses and analysis-sample constant items.
- Preserve the intentional scaled WLSMV index default and add the native Antigravity adapter.
