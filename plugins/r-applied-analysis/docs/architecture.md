# Architecture

## Responsibility

This plugin owns applied estimands and comparisons, ordinary and mixed regression, single-level missing-data procedures and complex-survey inference. It distributes procedural skills and conditional references.

The entry points follow the analytical task. Descriptive and comparative analysis owns unadjusted summaries and contrasts. Regression owns covariate-adjusted ordinary models. Mixed models own fitted random effects and the resulting predictions. Missing data owns incomplete-data decisions, single-level imputation and pooling. Survey owns design-based inference whenever the sampling structure governs variance.

## Internal organization

Each `SKILL.md` establishes scope, decision points and conditional reading. Analysis references keep native specification, estimation and interpretation together. Short tables and vectors stay inline when their values illustrate denominators or ties. Regression and survey references link to optional synthetic input preparation in their own skills. A small developer test executes documented synthetic code and checks substantive numerical invariants. It is deliberately separate from user-facing analysis recipes.

No runtime script, universal result extractor, model factory, shared environment loader, empty asset directory or generic routing skill is provided. Plugin-level docs record scope, staged work and evidence. Existing Codex/Claude manifests remain thin distribution metadata.

## Composition

| Task or boundary | Responsibility |
| --- | --- |
| Import semantics, labels, joins and observation keys | Data-wrangling capability; preserve its prepared table and substantive missingness |
| Denominators and inferential missing-data choice | This plugin distinguishes observed/model samples; r-missing-data owns single-level MI and pooling |
| Researcher-editable analytical code | Optional `r-analytic-coding-principles`; native examples already follow that style |
| Measurement reliability, latent models and technical SEM estimation | Psychometric/CFA-SEM capability; applied reasoning still owns adjustment, estimands and interpretation |
| Random effects/dependence modeling | r-mixed-models; a sampling PSU is not automatically a random effect |
| Repeated simulation and operating characteristics | Simulation capability; this plugin may supply a visible estimator |
| Editable research figures | Optional `r-research-visualization`; pass observations or verified estimates, scales and uncertainty |
| Publication tables | Optional `r-statistical-tables`; pass verified estimates, denominators, model scales and intervals |
| Document rendering and publication layout | Publishing capability; the analysis owns the numbers and uncertainty |

A single-plugin installation must remain understandable without sibling-plugin files, local cache paths or a particular MCP server. References point only inside this plugin or to public sources.

## Extension rule

Add a method only after a real task establishes its boundary and a class-specific numerical/behavioral case verifies estimation, extraction and researcher editability. Separate support for packages does not certify their combination. `parameters`/`performance` defaults do not justify changing a native estimator, sample or uncertainty method.
