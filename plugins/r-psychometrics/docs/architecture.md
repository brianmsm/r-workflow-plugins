# R Psychometrics Architecture

## Current responsibility

The plugin owns measurement decisions, not general data engineering or a new statistical API. Separate tasks cover item and score reliability, exploratory and confirmatory structure, group comparability and IRT.

Each skill has concise activation instructions and conditional references. References describe the input data and keep the analytical assumptions, native calls and interpretation together. Optional data preparation for reproducing the synthetic examples lives in linked references within each skill. The plugin contains the instructions and data preparation needed to run its examples.

The technical SEM home is `r-cfa-sem`. An observed-path model can use it without pretending to contain a measurement model. Its derived-parameter reference covers uncertainty for explicit functions of coefficients in identified single-level models. Ordinary regression interactions and conditional contrasts belong to the applied regression workflow. Research design, covariate rationale and causal interpretation remain substantive applied-analysis questions.

## Components that exist

- Skills with conditional method references, including path-diagram conventions for measurement and structural models.
- Codex and Claude compatibility manifests using the repository's existing layout.
- Plugin documentation separating support, roadmap, validation and integration handoff.
- Synthetic verification scripts execute the documented preparation and analysis blocks and check numerical identities, ordinal estimation, derived effects and interval provenance.

No generic router, custom estimator/extractor, external server, empty skill directory, generated analysis scaffold or automatic environment setup is included. Verification helpers are test mechanics, not an analysis API.

## Composition

| Neighboring capability | Boundary |
| --- | --- |
| R coding principles | Optional support for local editability; this plugin's examples already preserve native model blocks |
| Data preparation | Import, type/label integrity and implementing declared recodes; measurement validity and score rules remain here |
| Applied analysis | Sampling/design, covariate/causal arguments and general missing-data strategy; actual CFA/SEM estimator capabilities remain here |
| Simulation | Repeated DGP/execution/performance machinery; measurement assumptions and estimators can come from this plugin |
| Research outputs | Reader-facing visualization and table design; fitted quantities, calibration and reported scales remain here |
| Publishing | Document structure, tables/figures as artifacts and render delivery; not estimator selection |

Standalone examples can use the documented synthetic data and already-installed public R packages. Validation covers the specific combinations exercised by the test suites.

## Growth boundary

Keep multigroup CFA identification in the invariance skill, single-form calibration in IRT and anchored item comparisons in item analysis. The [linking skill](../skills/r-irt-linking-equating/SKILL.md) owns the decision to connect forms, the cross-form constraints, transformation direction and score conversion. A successful calibration or a nonsignificant DIF test alone cannot establish interchangeability. See the [roadmap](roadmap.md) for unsupported extensions.

The native package is always the estimation source of truth. psymetrics support is checked by fitted class and metric, and does not expand the plugin's methodological scope.
