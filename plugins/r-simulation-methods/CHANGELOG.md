# Changelog

## [Unreleased]

## [0.3.0] - 2026-12-22

### Added

- Use conditional SimDesign callbacks, replay preparation and recover completed rows after an interruption. Check saved condition labels and detect overlapping random streams across conditions with the `future` backend.
- Split work across Slurm jobs or offline computers, reconcile duplicate and missing tasks, and check external program results before pooling.
- Use `SimSolve()` in the power analysis skill to locate a target and confirm feasible sample sizes.

### Validation

- Local R tests covered interruption and recovery, emulated Slurm IDs, a separate R process and an analytical power benchmark. A real scheduler, transfers between machines, Mplus and CmdStan remain untested.

## [0.2.1] - 2026-12-17

### Changed

- Connect planning targets, paired method comparisons and failure denominators to displays of simulation results.

## [0.2.0] - 2026-12-14

### Changed

- Evaluate fixed-size sensitivity with a single power call across effect sizes.
- Add a synthetic-data skill for teaching datasets and fixtures, including explicit control of sample properties and examples with latent ordinal indicators.
- Add a power-analysis skill for prospective sample-size and precision planning, with verified analytical calculations and a latent-association Monte Carlo example.

## [0.1.2] - 2026-12-12

- Review the pilot separately for engine errors and recorded scientific failures before scaling up.
- Make eligible records, denominators and analytical benchmarks easier to follow in the synthetic slope study.
- Run the pilot separately from the complete study and use the smallest verified SimDesign calls for the study and stored-seed replay.

## [0.1.1] - 2026-11-29

- Linked the replication replay example to the study that supplies its design, callbacks and stored seeds.

## [0.1.0] - 2026-10-29

### Added

- Two independently usable skills for ADEMP simulation design and SimDesign execution/evaluation.
- Conditional references for precision planning, failure-aware metrics, installed API behavior, RNG recovery and storage.
- An original serial OLS slope study with natural non-identification, paired interval methods, analytical benchmarks, explicit denominators and Monte Carlo SE.
- Targeted validation of raw-result retention, engine NA/NaN/error behavior, fatal and warning diagnostics, exact seed replay, and local two-worker PSOCK reproducibility.
- Independently versioned Codex, Claude and Antigravity adapters at `0.1.0`.

### Boundaries

- rsimsum was documentation-reviewed and remains optional.
- Automatic interruption/resume, disk-backed result extraction, alternative parallel backends, distributed execution and external simulation engines are not established support claims.

### Release hardening

- Make lowercase `design` and top-level `store_results` explicit; retain failure denominators, computed benchmark values and all claimed Monte Carlo SEs.
- Add the native Antigravity adapter without changing simulation scope.
