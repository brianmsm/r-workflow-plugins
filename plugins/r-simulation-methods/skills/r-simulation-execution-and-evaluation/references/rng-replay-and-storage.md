# RNG, Replay and Storage

Read when preserving, replaying, extending or parallelizing a study. The examples below use SimDesign 2.28. Verify the installed version, especially for disk and parallel behavior.

## Preserve Randomness at the Right Unit

For an iteration-based generator, save the stream assigned to each original iteration and its inputs. Rerunning one task with the master seed can restart the first stream. Compare the replay with its original draw.

For the serial SimDesign study, create a seed mapping once for an ordered condition table. Before switching to `parallel = "future"` check [stream allocation](#future-streams).

```r
condition_seeds <- genSeeds(Design, iseed = 87105L)
```

Pass it to `runSimulation(seed = condition_seeds)`. Record the integer master seed, the returned seed objects, design order and RNG kind. In the tested route `genSeeds()` produces L'Ecuyer-CMRG streams; do not assume a scalar seed or `set.seed(); genSeeds()` consumes the same sequence. Avoid clock-based seeds, reseeding in `Generate()`/`Analyse()`, or generating seeds independently in workers.

Methods should see the same dataset. If their fitting algorithms also use randomness, preserve their seed policy or precomputed random inputs so adding a method does not accidentally redefine comparisons. Common random numbers across conditions require deliberate covariance-aware evaluation.

## Replay a Retained Replication

Enable `control = list(store_Random.seeds = TRUE)` when exact replay is needed. This also stores seeds for accepted records representing a failed method. Engine error seeds alone cannot recover these status-coded failures.

In the session holding the [starter study](../assets/bernoulli-slope-study.R), reuse its fitted `study`, ordered `Design`, callbacks and `fixed_objects` for replay:

```r
stored <- SimExtract(study, "random.seeds")
row_id <- 1L
rep_id <- 2L
seed_state <- as.integer(stored[[row_id]][rep_id, ])

replay <- runSimulation(
  design = Design[row_id, ],
  replications = 1L,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  fixed_objects = fixed_objects,
  load_seed = seed_state,
  max_errors = 1L,
  control = list(allow_na = TRUE)
)
SimResults(replay)
```

Use this block to reproduce a selected record in the inspection session. With an integer RNG state in `load_seed`, SimDesign runs one replication for the selected condition, serially and without automatic checkpointing. In SimDesign 2.28, a one-replication call defaults to stopping on a fatal error even though its testing message says the flag is disabled. Choose row and replication IDs from the saved mapping. Compare the estimates, intervals and status flags of a successful record and an expected failed record.

With `include_replication_index` a one-draw replay can have index 1 even when it reproduces draw 4. Preserve the original ID separately. If the callback indexes inputs or external seeds by draw number, restore those inputs explicitly.

For an engine exception, inspect `SimErrors(result, seeds = TRUE)` or `SimExtract(result, "error_seeds")` and extract the one integer RNG-state column matching the condition/message. Inspect its actual shape. A fatal run can abort before a returned object exists; use a bounded debug reproduction or explicitly planned disk seed capture for that use case. Do not promise fatal recovery from an empty error table.

Warning seeds require a separate `store_warning_seeds` policy. Counting warnings does not require it, and the basic starter stores all retained-replication states instead. Validate mixed warning/error paths before relying on additional seed collectors.

## Save the Experiment, Not Just a Table

For a small in-memory study, `save = FALSE` avoids automatic checkpoint files; it does not prevent a later explicit `saveRDS()` of the complete experiment. Keep:

- Design and its ordering, fixed objects, callbacks or exact source revision/hash.
- Planned/actual counts, raw replication records, statuses and summaries.
- Master/condition/replication seeds and RNG kind.
- Engine errors/warnings, session/package versions, and relevant backend settings.
- Explicit output destinations and the analytical benchmark used for validation.

The example stores these in a local RDS plus human-readable CSVs and a plot. Do not distribute raw private data or logs as plugin resources.

## Disk results and recovery

Use `store_results` for raw outputs in memory, `save_results` for per-condition files and `save` for checkpointing. Use `filename` for a completed result object. Keep the saved row files with it. Read numbered files with [SimRead](https://philchalmers.github.io/SimDesign/reference/SimRead.html) and inspect `$condition` alongside `$results`. Reserve `readRDS()` for actual RDS files such as the [array pieces](simdesign-batches.md).

Start in a fresh run directory with the [small execution definitions](simdesign-workflow.md#small-execution-example) through `policy`. Record the actual row directory before relying on recovery. Existing names can acquire suffixes.

```r
disk <- runSimulation(
  design = Design,
  replications = 5L,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  seed = genSeeds(Design, iseed = 362L),
  save = TRUE,
  resume = TRUE,
  store_results = FALSE,
  save_results = TRUE,
  save_details = list(out_rootdir = ".", save_results_dirname = "draws"),
  max_errors = 1L,
  control = policy
)
disk
```

After an interruption keep the checkpoint and partial row directory together. Match the design **values and order**, replications, seeds, callbacks, fixed inputs, backend and package versions to the original run before relaunching the same call. Column names alone can pass a compatibility check after a condition changed. Inspect which rows were saved and reconcile all IDs and counts after restart. For changed inputs use a new directory.

When only the summary changes, [recompute it](https://philchalmers.github.io/SimDesign/reference/reSummarise.html) from intact raw files. First reproduce the original. Here each row should have five estimates.

```r
reSummarise(Summarise, dir = "draws")
Count <- function(condition, results, fixed_objects) {
  c(attempts = nrow(results), usable = sum(is.finite(results$estimate)))
}
reSummarise(Count, dir = "draws")
```

Two failure signals in 2.28 matter for this route.

- If `SimResults(disk)` reports no saved results after resume, inspect the recorded directory with `SimRead("draws/results-row-2")` and use `reSummarise(dir = ...)`. The result can lose the path while the rows remain intact.
- For selected rows, `SimResults(disk, which = 2)` can label the second condition's estimates with the first condition's settings. Read all rows before filtering when feasible. Otherwise reconcile the numbered file and its stored condition with the original design before attaching labels.

## Continuing and Scaling

A fresh rerun with the same seeds is a reproduction, not an additional independent batch. New batches need nonoverlapping streams and unique identities. Preserve old outputs; do not clean or overwrite a run to disguise a restart. Resume only with compatible design order, callbacks, fixed objects, versions and stored state. A changed method is a new run unless a documented re-summary of unchanged raw records is sufficient.

For local parallel execution, first validate serial results and then choose one backend and a small worker count. Source helpers before launching, pass ordinary objects through `fixed_objects` and use `packages` or qualified calls for worker dependencies. A separate `check.globals = TRUE` call reports potential globals. Confirm helper availability in a real worker pilot, especially inside a wrapper.

For `parallel = TRUE` record whether the installed version used mirai or a parallel cluster. For `parallel = "future"` the active plan controls workers. Restore the previous plan after changes and close only clusters created for this run. Set BLAS/OpenMP limits before starting workers when nested threads would exceed the allocation.

The executed local check used `parallel = TRUE, ncores = 2L` with `control = list(use_mirai = FALSE, type = "PSOCK", allow_na = TRUE, allow_nan = TRUE, stop_on_fatal = TRUE, store_Random.seeds = TRUE)`, `max_errors = 1L`, and the starter's callbacks, fixed objects and condition seeds. It repeated exactly within PSOCK and replayed a stored parallel replication exactly. **Serial and PSOCK raw scientific outputs differed under the same condition seeds.** This is an observed boundary, not evidence that either backend reproduces the other's replicate sequence. Preserve a chosen backend when exact realization matters, or explicitly design and test a backend-independent replication stream.

Use a tiny same-backend repeat, compare scientific records, and test a replication replay. Test cross-backend equivalence only if it will be promised. Matching seed labels alone do not prove identical consumption.

## Future streams

A repeated run can match exactly while two conditions reuse draws. With SimDesign 2.28 and future.apply 1.21.0, adjacent `genSeeds(Design, iseed = ...)` starts gave just seven distinct RNG states for two conditions of six attempts each. When independence is intended, compare **complete** stored RNG states across conditions. A collision invalidates an independence-based comparison. Preserve the paired input within a replication.

For this fixed-budget pilot reserve six streams per condition and pass only each block's starting state. Use the [small execution definitions](simdesign-workflow.md#small-execution-example) through `policy` and the intended future plan.

```r
B <- 6L
streams <- genSeeds(nrow(Design) * B, iseed = 4444L)
starts <- seq(1L, length(streams), by = B)
trial <- runSimulation(
  design = Design,
  replications = B,
  parallel = "future",
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  seed = streams[starts],
  save = FALSE,
  resume = FALSE,
  max_errors = 1L,
  control = policy
)
states <- do.call(rbind, SimExtract(trial, "random.seeds"))
nrow(unique(states))
```

Expect 12 distinct starts here. Recheck the intended plan and budget. Increasing `B` changes this allocation, and materializing every stream costs memory. For larger runs prefer a verified serial or cluster setup if separate blocks cannot be assured. Distinct states alone do not prove independence. [future.apply RNG](https://future.apply.futureverse.org/reference/future_lapply.html)

Primary API sources: [genSeeds](https://philchalmers.github.io/SimDesign/reference/genSeeds.html), [SimExtract](https://philchalmers.github.io/SimDesign/reference/SimExtract.html), [SimResults](https://philchalmers.github.io/SimDesign/reference/SimResults.html), [runSimulation](https://philchalmers.github.io/SimDesign/reference/runSimulation.html). Check the installed version: older prose can use seed extractor names that differ from the working `"random.seeds"` key.
