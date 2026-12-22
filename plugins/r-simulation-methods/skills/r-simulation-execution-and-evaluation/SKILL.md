---
name: r-simulation-execution-and-evaluation
description: "Implement, debug, replay and evaluate Monte Carlo studies in R. Use for SimDesign callbacks, failure denominators, Monte Carlo uncertainty, saved results, parallel workers, Slurm arrays, offline batches or external estimators called within replications."
---

# R Simulation Execution and Evaluation

Execute the specified experiment and retain enough evidence to explain every denominator. If its scientific target is unresolved, first establish ADEMP, using `r-simulation-design` when available. Do not substitute a runnable simulation for a defined study.

## Implement and Pilot

1. Confirm the installed package version and relevant API against its help/source. A local source checkout or website can describe a different version.
2. Use visible `createDesign()`, `Generate()`, `Analyse()`, `Summarise()` and `runSimulation(design = Design, ...)` calls. Keep `store_results` at top level, not inside `control`. Keep fixed population quantities in `fixed_objects`; generate replicate-varying quantities in `Generate()`. Keep native models, interval rules and diagnostics inside an understandable analysis callback.
3. Run a small serial pilot in the inspection session before scaling. Inspect raw results, return names/types, diagnostic counts, and one analytical or independently computed target.
4. Compare methods on the same generated data. Record a stable condition/replication/method identity before filtering, reshaping or pairing results.

Read [SimDesign workflow](references/simdesign-workflow.md) for implementation and the validated starter. The [synthetic slope study](assets/bernoulli-slope-study.R) is an editable complete example, not a universal runner. It requires no private files or sibling plugin.

## Preserve Failures as Results

SimDesign can replace thrown errors and numeric `NA`/`NaN` outputs with newly generated data. That behavior can change a fixed-attempt evaluation into a selected-success experiment.

- Return explicit scientific failure and eligibility flags with stable result fields. Preserve unavailable estimates/intervals without inventing zeros. Use and test `allow_na`/`allow_nan` deliberately.
- Distinguish expected method failure from an invalid DGP condition and an unexpected programming error. Catch only recognized method failures when necessary; let unknown exceptions stop the pilot. For the validated fixed-attempt recipe, `max_errors = 1L` plus `stop_on_fatal = TRUE` prevents silent replacement after a thrown exception.
- Inspect `SimResults()`, `SimErrors()`, `SimWarnings()`, and the result's fatal-termination field when present. Empty engine-error tables do not mean that all fitted methods succeeded.
- Do not blanket-convert warnings to errors or remove missing values before defining eligibility. A fatal/incomplete run is not a completed cell with zero failures.

Read [Failures and performance](references/failures-and-performance.md) before changing error policy or computing bias, RMSE, coverage, power or MCSE. It defines conditional metrics, all-attempt joint rates, edge cases and optional `rsimsum` use.

## Reproduce, Scale and Report

For comparing scenarios, plot the operating characteristic against the design factor with Monte Carlo uncertainty and any target line. Use a table for exact attempted, usable and failed counts with the applicable denominators. For a method difference, plot the paired estimate and its Monte Carlo interval on shared usable replications. Report how many pairs remain and whether selective failures limit the comparison. Leave cells without usable results visibly unavailable. For presentation consult `r-research-visualization` or `r-statistical-tables` if available.

Use recorded seeds and preserve the design-to-seed mapping. Replay a saved replication, including a failed method outcome, before claiming reproducibility. For SimDesign use the [retained replication state](references/rng-replay-and-storage.md#replay-a-retained-replication). For other backends preserve the [iteration stream](references/rng-replay-and-storage.md#preserve-randomness-at-the-right-unit).

Choose the extra steps only for the requested execution mode.

- For conditional generators, methods or stochastic preparation, check [callback behavior](references/simdesign-workflow.md#conditional-callbacks-and-preparation).
- For disk-backed results use `SimRead()` on numbered row files. Verify their [condition labels and checkpoints](references/rng-replay-and-storage.md#disk-results-and-recovery) before extraction, restart or re-summary.
- For local parallelism check [worker setup and replay](references/rng-replay-and-storage.md#continuing-and-scaling). With `parallel = "future"` check for [overlapping streams across conditions](references/rng-replay-and-storage.md#future-streams). For Slurm or disconnected computers use [one shared array plan](references/simdesign-batches.md).
- For Mplus, CmdStan or another executable inside a replication, check [external programs](references/external-programs.md) before launching workers.

Report planned attempts, completed records, fit/convergence/admissibility counts where applicable, usable estimates/SEs/intervals, failures, metrics with denominators, MCSE and its assumptions, seed/version provenance, and validation limits. Keep raw records and an editable performance display alongside summaries.

For a simulation-based sample size search with `SimSolve()` use `r-power-analysis` when available. Function boundaries and iteration are justified for replication. For ordinary exploratory code consult `r-analytic-coding-principles` if available.
