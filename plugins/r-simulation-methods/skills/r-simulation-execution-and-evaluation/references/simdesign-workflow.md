# SimDesign Workflow

Read to implement a specified experiment. Runtime validation used **R 4.6.1 and SimDesign 2.28**. The separately inspected source checkout declared **2.25.4**; source inspection alone is not a compatibility claim for that version. Use the installed help and namespace when sources differ. Primary API: [runSimulation](https://philchalmers.github.io/SimDesign/reference/runSimulation.html).

## Keep the Scientific Code Visible

`createDesign()` defines the condition rows. `Generate(condition, fixed_objects)` creates one dataset; `Analyse(condition, dat, fixed_objects)` evaluates the methods on it; `Summarise(condition, results, fixed_objects)` computes one condition's operating characteristics. Prefer explicit `condition$factor` accesses to attaching columns into the calling environment.

Use `fixed_objects` for constants and population parameters that must not be regenerated. For costly condition-specific inputs, see [preparation](#conditional-callbacks-and-preparation).

Systematic replication justifies functions and iteration. It does not justify hiding formulas, convergence criteria, interval rules or scientific exclusions behind a universal model wrapper. Prefer a named numeric analysis vector with stable fields. Multiple methods can share one callback or use the native named list of analysis functions; choose the clearer representation and validate its field names.

## The Complete Synthetic Example

Read/adapt [bernoulli-slope-study.R](../assets/bernoulli-slope-study.R) for the initial route. It has four conditions, one native OLS model per dataset and two interval rules. Its only scientific non-identification mechanism is no variation in a binary predictor. Each of 500 planned samples per cell leaves a record.

The script contains:

- Explicit ADEMP decisions and fixed population parameters.
- A serial study retaining unavailable estimates with flags.
- Separate estimate, SE and interval counts, bias, empirical SE, mean model SE, RMSE, coverage, all-attempt joint rates and MCSE.
- Paired t-minus-normal coverage differences.
- Analytical failure, RMSE and interval-coverage benchmarks.
- An editable ggplot2 display and local CSV/RDS/PNG outputs, including seeds and session metadata.

Run from the plugin directory:

```sh
Rscript --vanilla skills/r-simulation-execution-and-evaluation/assets/bernoulli-slope-study.R
```

The output directory is explicit in the script. Adapt that destination and the source fingerprint path when copying the example into another project. The script does not change the working directory, install packages or restore an environment. It uses ordinary installed SimDesign, dplyr, tidyr, ggplot2 and occasional readr/scales calls.

## Fixed-Attempt Execution Policy

Use the starter's previously defined design, callbacks, fixed objects and condition seeds.

```r
study <- runSimulation(
  design = Design,
  replications = 500L,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  fixed_objects = fixed_objects,
  seed = condition_seeds,
  save = FALSE,
  max_errors = 1L,
  control = list(
    allow_na = TRUE,
    stop_on_fatal = TRUE,
    store_Random.seeds = TRUE
  )
)
```

Use lowercase `design`, even when the object is named `Design`. The verified defaults run serially and keep raw results in memory. `save = FALSE` disables the automatic temporary checkpoint. `allow_na = TRUE` retains the starter's status-coded unavailable estimates. `max_errors = 1L` and `stop_on_fatal = TRUE` stop the study at its first unexpected thrown error. `store_Random.seeds = TRUE` supports exact replay. Callbacks that deliberately emit both `NA` and `NaN` need a separate check of both controls.

Read [failures and performance](failures-and-performance.md) before changing this policy. A different study can deliberately reject invalid DGP draws, but must then report those draws and its conditional target.

## Verify Before Increasing Work

In the inspection session, define the callbacks and run two design rows with three replications each before launching the full study. Reuse the call above with `design = Design[1:2, ]`, `replications = 3L` and `seed = condition_seeds[1:2]`. SimDesign 2.28 uses different defaults below three replications. Assign this short run to `pilot`. Check `SimResults(pilot)` for the six attempted rows, valid estimates and recorded failures. Look at `SimErrors(pilot)` and `SimWarnings(pilot)` for engine issues before scaling up. Keep these trial results separate from `study`.

Inspect `SimResults(study)` for raw records, not only the printed condition summary. In the validated numeric-vector/in-memory route it returns a tibble with design columns repeated for each retained replication. Add a within-condition replication ID before filtering. Do not assume every list/data-frame analysis output or disk-storage route has the same shape.

Inspect `SimErrors(study)` and `SimWarnings(study)`. With the starter, expected rank deficiencies appear in explicit scientific flags while engine error/warning tables are empty. This is a correct distinction, not absence of failures.

Keep the final object's `FATAL_TERMINATION` field if present; it can exist when `SimErrors()` is empty. Never certify completion from the error table alone. Under this starter's strict policy a fatal exception aborts instead of producing an apparently complete summary.

Read [RNG, replay and storage](rng-replay-and-storage.md) before claiming reproducibility across sessions, checkpoints or backends. Preserve the design, callbacks, fixed quantities, package versions and seed mapping together. A successful tiny pilot establishes execution mechanics; the analytical benchmark and precision assessment answer separate questions.

## Conditional callbacks and preparation

Prefer one callback when several methods share a fit. For independently maintained methods, `analyse = list(Mean = A1, Median = A2)` passes the same draw to both. If `A2` starts with `AnalyseIf(condition$n >= 10, condition)` and returns `c(center = median(dat))`, `Median.center` can be absent inside `Summarise()` for smaller samples. Check the planned applicability first. A skipped method contributes no attempt for that method. A missing field in an applicable method needs investigation. The combined raw table may show `NA` for both situations.

For a list of generators, the first applicable function wins. Put `GenerateIf(test, condition)` before generating anything and check that every design row reaches its intended generator. Test conditional callbacks on the actual backend. If workers cannot see the callback list, try a single explicit dispatch function and verify the same outcomes.

Use `prepare(condition, fixed_objects)` to return an updated list once per executed row. A random population drawn here can change across pieces of one split condition. If the population must stay fixed, generate and save it once per original condition and load it by stable ID. For stochastic preparation record both the realization and its seed. With `store_Random.seeds = TRUE`, pass `SimExtract(study, "prepare_seeds")[[row_id]]` as `load_seed_prepare` alongside the [replication seed](rng-replay-and-storage.md#replay-a-retained-replication). Compare both the prepared truth and the analysis result.

## Small execution example

Use this two-condition pilot for the disk, array and external-program examples. It estimates the RMSE of a sample mean for a standard normal population. With `include_replication_index`, return the active index inside the callback. In SimDesign 2.28 the design column `REPLICATION` in stored output can stay at zero.

```r
library(SimDesign)
Design <- createDesign(n = c(5L, 12L))
Generate <- function(condition, fixed_objects) {
  rnorm(condition$n)
}
Analyse <- function(condition, dat, fixed_objects) {
  c(draw = condition$REPLICATION, estimate = mean(dat))
}
Summarise <- function(condition, results, fixed_objects) {
  c(rmse = sqrt(mean(results$estimate^2)))
}
policy <- list(
  include_replication_index = TRUE,
  stop_on_fatal = TRUE,
  allow_na = TRUE,
  allow_nan = FALSE,
  store_Random.seeds = TRUE
)
```

Run the pilot in a separate session before distributing work. Inspect the draw indices and compare RMSE with the calculation from the raw rows. Three draws per cell check execution only.

```r
pilot <- runSimulation(
  design = Design,
  replications = 3L,
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  seed = genSeeds(Design, iseed = 173L),
  save = FALSE,
  resume = FALSE,
  max_errors = 1L,
  control = policy
)
SimResults(pilot)
```
