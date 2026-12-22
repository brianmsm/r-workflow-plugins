# External estimators inside SimDesign

Use this route when a replication launches another process. Verify the executable, template, working directory, output parser and any license on the target worker with a known case first. Keep external random seeds and model versions alongside the simulation seeds. Replaying R alone cannot reproduce a separate engine's random draws.

## Check the process boundary

Use the [small execution definitions](simdesign-workflow.md#small-execution-example) through `policy`. This local pilot launches a second R process to calculate the sample mean. Compare with the in-process mean on the same input. Substitute the actual program and parser only after checking their contract.

```r
worker <- tempfile(fileext = ".R")
writeLines(
  c(
    "paths <- commandArgs(trailingOnly = TRUE)",
    "sample_data <- readRDS(paths[1])",
    "saveRDS(mean(sample_data), paths[2])"
  ),
  worker
)

External <- function(condition, dat, fixed_objects) {
  folder <- tempfile(paste0("draw-", condition$REPLICATION, "-"))
  if (!dir.create(folder)) {
    stop("Cannot create worker directory")
  }
  input <- file.path(folder, "input.rds")
  output <- file.path(folder, "result.rds")
  saveRDS(dat, input)
  status <- system2(
    fixed_objects$command,
    c("--vanilla", shQuote(c(fixed_objects$script, input, output))),
    stdout = file.path(folder, "stdout.log"),
    stderr = file.path(folder, "stderr.log"),
    timeout = 30
  )
  if (status != 0L || !file.exists(output)) {
    stop("Check process status ", status, " and files in ", folder)
  }
  estimate <- readRDS(output)
  if (!is.numeric(estimate) || length(estimate) != 1L || !is.finite(estimate)) {
    stop("Invalid mean in ", output)
  }
  c(draw = condition$REPLICATION, estimate = estimate, direct = mean(dat))
}

external <- runSimulation(
  design = Design,
  replications = 3L,
  generate = Generate,
  analyse = External,
  summarise = Summarise,
  fixed_objects = list(
    command = file.path(R.home("bin"), "Rscript"),
    script = worker
  ),
  seed = genSeeds(Design, iseed = 173L),
  save = FALSE,
  resume = FALSE,
  max_errors = 1L,
  control = policy
)
SimResults(external)
```

This [system2](https://stat.ethz.ch/R-manual/R-devel/library/base/html/system2.html) example uses session-temporary files. For postmortem review use a run directory keyed by condition, task, draw, method and attempt. Keep logs for failed attempts and avoid reusing prior output. A zero exit status still requires a readable result for the correct parameter and scale. Investigate missing files, bad schemas and unexpected exit codes as execution defects.

If timeouts or estimator nonconvergence are prespecified method outcomes, return a stable record with the status category, exit code if available, diagnostic flags and unavailable estimates as `NA_real_`. Adapt `Summarise` to the [eligibility rules](failures-and-performance.md#define-the-eligible-sets) before running that study. Keep the draw for other methods. Do not retry until a fit succeeds.

## Engine-specific checks

- **Mplus.** Render a separate input and data file for each attempt, including any auxiliary paths. Point [runModels](https://michaelhallquist.github.io/MplusAutomation/reference/runModels.html) at that input with a private log, or call the configured executable. Read the matching output with `MplusAutomation::readModels()`. Check termination, errors, warnings, admissibility and the exact parameter row, including group and standardization. Check that the engine saw the intended sample and missing code.
- **CmdStan.** Compile once per compatible model and platform. Make the executable available to each worker. Supply explicit [sampling](https://mc-stan.org/cmdstanr/reference/model-method-sample.html) seeds, chain IDs and separate output directories. Budget parallel chains and threads within each worker. Inspect return codes, [divergences and tree depth](https://mc-stan.org/cmdstanr/reference/fit-method-diagnostic_summary.html), R-hat and effective sample sizes for the quantities used. A short pilot checks transport and parsing. Convergence requires adequate chains and draws.

Test a known success and a recognized failure in the intended environment before claiming either engine works there.
