# Changelog

## [Unreleased]

## [0.3.0] - 2026-12-17

### Added

- Query Parquet datasets with Arrow and DuckDB. Check translation support and keep the result small enough to collect.

### Changed

- Point audit scripts to the shared guidance on separating verification from findings the reader needs.
- Route local transformations to supporting examples when a decision about eligibility, grouping, joins or repeated measures remains open.
- Adapt imports and transformations to the project table style. Check missing keys and unintended changes to source objects.

## [0.2.0] - 2026-12-14

### Changed

- Use the same missing-key policy for coverage checks and joins. Detect gaps inside scheduled windows and separate repeated visits from duplicate records.
- Distinguish exact audit counts from reader-facing rate comparisons and restricted locators.
- Add a research data audit separating documented violations from patterns for review.

## [0.1.1] - 2026-12-12

- Show when to protect long identifiers and how to inspect date conversion separately from initial parsing.
- Prefer readable table-first pipelines for ordinary transformations and grouped summaries.
- Separate audit findings and agreed transformations from checks for possible future input failures.
- Clarified when default imports preserve required distinctions and how to choose row-filtering verbs with missing conditions.
- Demonstrate an ordinary CSV audit with a bundled input. Keep parser inspection separate from the audit output, with other examples for documented token distinctions and unattended rejection policies.
- Make join coverage, reshaping and usable denominators visible in the worked examples.

## [0.1.0] - 2026-10-29

### Added

- Two focused skills for research-data import/types and transformation/integration.
- Conditional references for delimited/Excel import and export metadata, labelled and missing-value semantics, declared recodes and aggregation, equality joins and stacking, and repeated-observation reshaping.
- Small synthetic numerical cases covering leading-zero identifiers, partial value labels and SPSS user missings, cardinality and unmatched joins, recorded versus absent occasions, and usable aggregation denominators.
- Compatible Codex, Claude and Antigravity skills-only manifests without new runtime dependencies.

### Scope

- First independently tagged release, with all supported host manifests at `0.1.0`.
- In-memory research tables and supplied deterministic rules. Imputation, score validity, sampling variances, inferential models, database backends and production orchestration remain outside the initial support claim.
- Structural, numerical and bounded agent evidence are reported separately in `docs/validation.md`.

### Release hardening

- Add the native Antigravity adapter and tag-pinned developer-evidence links that remain valid when individual skills are extracted.
