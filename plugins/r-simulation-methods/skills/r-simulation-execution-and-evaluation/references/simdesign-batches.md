# SimDesign arrays on Slurm or offline machines

Use the same plan for both. One task runs one expanded row. If a single process can finish the job, use [ordinary execution or checkpointing](rng-replay-and-storage.md#disk-results-and-recovery).

## Freeze the plan

Start with the definitions from the [small execution example](simdesign-workflow.md#small-execution-example) through `policy`. Run its serial pilot separately. Put those definitions and the block below in `plan.R`. This splits 12 attempts per condition into 6 + 6 and 4 + 4 + 4. Check integer allocation before launching. Use an explicit vector of split counts, even when equal.

```r
target <- rep(12L, nrow(Design))
parts <- c(2L, 3L)
master <- 4872L
stopifnot(
  length(parts) == nrow(Design),
  all(parts > 0),
  all(target %% parts == 0)
)
expanded <- expandDesign(Design, repeat_conditions = parts)
counts <- expandReplications(target, repeat_conditions = parts)
ids <- seq_len(nrow(expanded))
tibble::tibble(id = ids, expanded, attempts = counts)
```

Preserve the exact plan, code revision, package versions, fixed inputs and task assignments. Copy the full plan to each worker. Subsetting or reordering it can silently change which stream a task receives. Use a single recorded `iseed` across tasks. [runArraySimulation](https://philchalmers.github.io/SimDesign/reference/runArraySimulation.html) derives streams by expanded row. Precompute any shared random population before splitting.

## Run one task

Save as `job.R` beside `plan.R`. Use a clean run directory and one R process per task. The package appends a row suffix to a stem without hyphens. It writes one RDS with the retained results. Use `store_results` here and reserve `save_results` for ordinary runs. Set `verbose` consistently. In 2.28 a Slurm task can otherwise add a `RAM_USED` column that prevents pooling with a manual rerun.

```r
source("plan.R")
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
  stopifnot(length(args) == 1L, args %in% as.character(ids))
  id <- as.integer(args)
} else {
  id <- getArrayID(type = "slurm")
}
stopifnot(id %in% ids)
runArraySimulation(
  design = expanded,
  replications = counts,
  iseed = master,
  arrayID = id,
  dirname = "jobs",
  filename = "piece",
  generate = Generate,
  analyse = Analyse,
  summarise = Summarise,
  store_results = TRUE,
  parallel = FALSE,
  verbose = FALSE,
  max_errors = 1L,
  control = policy
)
```

**Offline.** Assign disjoint IDs to each computer. For example, run `Rscript --vanilla job.R 1` and repeat for each assigned ID. Copy completed files back to separate subdirectories of `incoming/` by machine or attempt. Keep duplicates visible until reconciled.

**Slurm.** For the five rows above use this [job array](https://slurm.schedmd.com/job_array.html) from a directory visible to every task. Match the upper bound to `length(ids)`. Create any log directories before submission. Set numeric thread limits before starting R on either route. Account for nested workers, chains and library threads in the CPU allocation.

```sh
#!/bin/bash
#SBATCH --array=1-5
#SBATCH --cpus-per-task=1
#SBATCH --output=task-%A-%a.log
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
Rscript --vanilla job.R
```

## Reconcile before pooling

Run the following with the original `plan.R`. Use `"jobs"` for a single shared output directory. With offline copies use `"incoming"`. Compare names before any flattening or overwriting. A missing task and a duplicate can leave the attempted count unchanged.

```r
source("plan.R")
files <- list.files(
  "jobs",
  pattern = "[.]rds$",
  recursive = TRUE,
  full.names = TRUE
)
expected <- paste0("piece-", ids, ".rds")
stopifnot(identical(sort(basename(files)), sort(expected)))
files <- files[match(expected, basename(files))]
streams <- genSeeds(expanded, iseed = master)

for (i in ids) {
  piece <- readRDS(files[i])
  raw <- SimResults(piece)
  stopifnot(
    identical(SimExtract(piece, "Design.ID"), attr(expanded, "Design.ID")[i]),
    identical(SimExtract(piece, "seeds")[[1]], streams[[i]]),
    all(c("arrayID", "n", "draw") %in% names(raw)),
    nrow(raw) == counts[i],
    all(raw$arrayID == i),
    all(raw$n == expanded$n[i]),
    all(sort(raw$draw, na.last = TRUE) == seq_len(counts[i]))
  )
}
```

The array ID identifies the task. `Design.ID` groups tasks under the original condition for collection. For a flat directory `SimCheck("jobs/")` helps locate missing or empty files. Investigate unreadable files, unexpected IDs, differing inputs or versions, fatal rows and partial counts. Preserve rejected attempts separately. Relaunch only unresolved IDs under the unchanged plan in a fresh destination. A replacement repeats its stream and must enter the final analysis only once.

For a common target, check the per-condition totals before [collection](https://philchalmers.github.io/SimDesign/reference/SimCollect.html). For unequal targets compare counts by original condition against the plan instead.

```r
stopifnot(length(unique(target)) == 1L)
complete <- SimCollect(
  files = files,
  check.only = TRUE,
  target.reps = target[1]
)
stopifnot(isTRUE(complete))
pooled <- SimCollect(files = files)
pooled
SimResults(pooled)
```

If collection fails while comparing package versions, inspect `SimExtract(piece, "sessionInfo")` across tasks. In 2.28 even a change in the set of loaded packages can break this comparison. Match package names and versions before pooling.

Verify the pooled RMSE from individual squared errors. Averaging piece RMSEs changes the quantity. Review `SimErrors(pooled)`, `SimWarnings(pooled)` and method failures. Keep the piece files for replay. The pooled object can lack their RNG states.
