# Run from the plugin directory with Rscript --vanilla tests/advanced-simdesign.R.
# All outputs, worker scripts and deliberate interruptions stay in a temporary directory.
library(SimDesign)
Sys.setenv(TZ = "UTC")
root <- normalizePath("skills")
execution <- "r-simulation-execution-and-evaluation"
blocks <- function(file, skill = execution) {
  lines <- readLines(file.path(root, skill, "references", file))
  starts <- which(lines == "```r")
  ends <- which(lines == "```")
  lapply(starts, function(start) {
    lines[seq.int(start + 1L, min(ends[ends > start]) - 1L)]
  })
}
run <- function(code) eval(parse(text = code), envir = .GlobalEnv)
child <- function(script, args = character(), env = character(), status = 0L) {
  result <- system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", script, args),
    env = env,
    stdout = "process.log",
    stderr = "process.log"
  )
  if (result != status) stop(paste(readLines("process.log"), collapse = "\n"))
}
must_fail <- function(expr) {
  stopifnot(inherits(try(force(expr), silent = TRUE), "try-error"))
}
scratch <- tempfile("simdesign-")
dir.create(scratch)
setwd(scratch)

small <- tail(blocks("simdesign-workflow.md"), 2)
definitions <- small[[1]]
run(definitions)
sample_draws <- run(small[[2]])
stopifnot(
  identical(sample_draws$draw, rep(as.numeric(1:3), 2)),
  nrow(sample_draws) == 6L
)

# A real child process stops after the first row. Resume and compare each
# saved record and the recomputed summary with a clean uninterrupted run.
rng_code <- blocks("rng-replay-and-storage.md")
disk_code <- rng_code[3:4]
writeLines(
  c(
    definitions,
    "original <- Generate",
    "Generate <- function(condition, fixed_objects) {",
    "  if (condition$n == 12L) quit(save = 'no', status = 73L, runLast = FALSE)",
    "  original(condition, fixed_objects)",
    "}",
    disk_code[[1]]
  ),
  "interrupt.R"
)
child("interrupt.R", status = 73L)
stopifnot(length(list.files("draws")) == 1L)
first <- SimRead("draws/results-row-1")
run(disk_code[[1]])
resumed <- disk
counts <- run(disk_code[[2]])
stopifnot(all(counts$attempts == 5L), all(counts$usable == 5L))
rows <- lapply(1:2, function(i) SimRead(paste0("draws/results-row-", i)))
stopifnot(
  identical(first$results, rows[[1]]$results),
  identical(reSummarise(Summarise, dir = "draws")$rmse, resumed$rmse)
)
dir.create("clean")
setwd("clean")
run(disk_code[[1]])
full <- SimResults(disk)
stopifnot(identical(disk$rmse, resumed$rmse))
for (i in 1:2) {
  actual <- rows[[i]]
  subset <- full[full$n == Design$n[i], ]
  stopifnot(
    actual$condition$n == Design$n[i],
    identical(actual$results$draw, subset$draw),
    identical(actual$results$estimate, subset$estimate)
  )
}
setwd(scratch)
cat("PASS disk recovery, raw identities and re-summary\n")

# Exercise the future route even without worker sockets, using its sequential plan.
if (
  requireNamespace("future", quietly = TRUE) &&
    requireNamespace("future.apply", quietly = TRUE)
) {
  previous <- future::plan(future::sequential)
  stopifnot(run(rng_code[[5]]) == B * nrow(Design))
  initial <- SimResults(trial)
  stopifnot(
    run(rng_code[[5]]) == B * nrow(Design),
    identical(initial, SimResults(trial))
  )
  future::plan(previous)
  cat("PASS distinct future states across conditions and repeatability\n")
} else {
  cat("SKIP future stream checks require future and future.apply\n")
}

# Run each task in a fresh process. Exercise manual and environment-supplied IDs.
batch <- blocks("simdesign-batches.md")
writeLines(c(definitions, batch[[1]]), "plan.R")
writeLines(batch[[2]], "job.R")
for (id in c(1, 2, 4, 5)) {
  child("job.R", as.character(id))
}
stopifnot(identical(
  suppressWarnings(SimCheck("jobs/"))$Missing_Row_Conditions,
  3L
))
must_fail(run(batch[[3]]))
# A copy of another four-attempt task fills the count but uses the wrong stream.
stopifnot(file.copy("jobs/piece-4.rds", "jobs/piece-3.rds"))
must_fail(run(batch[[3]]))
stopifnot(file.rename("jobs/piece-3.rds", "rejected.rds"))
child("job.R", env = c("SLURM_ARRAY_TASK_ID=3", "SLURM_JOB_ID=4001"))
stopifnot(file.copy("jobs/piece-3.rds", "jobs/duplicate.rds"))
must_fail(run(batch[[3]]))
stopifnot(file.rename("jobs/duplicate.rds", "duplicate.rds"))
run(batch[[3]])
combined <- run(batch[[4]])
stopifnot(
  nrow(combined) == sum(target),
  !anyDuplicated(combined[c("arrayID", "draw")]),
  identical(as.numeric(table(combined$arrayID)), counts),
  all(pooled$REPLICATIONS == target)
)
for (i in seq_len(nrow(Design))) {
  estimates <- combined$estimate[combined$n == Design$n[i]]
  stopifnot(
    length(estimates) == target[i],
    sqrt(mean(estimates^2)) == pooled$rmse[i]
  )
}
# The same task in a separate destination reproduces the original records.
dir.create("replay")
stopifnot(all(file.copy(c("plan.R", "job.R"), "replay")))
setwd("replay")
child("job.R", "3")
replayed <- SimResults(readRDS("jobs/piece-3.rds"))
setwd(scratch)
stopifnot(identical(
  replayed$estimate,
  combined$estimate[combined$arrayID == 3]
))
# Simulate transfers into separate directories. Preserve repeated attempts
# under the original basename so no copy can mask a missing task.
dir.create("incoming/first", recursive = TRUE)
dir.create("incoming/second", recursive = TRUE)
stopifnot(
  all(file.copy(files[1:2], "incoming/first")),
  all(file.copy(files[3:5], "incoming/second"))
)
offline <- sub('"jobs"', '"incoming"', batch[[3]], fixed = TRUE)
run(offline)
stopifnot(identical(run(batch[[4]]), combined))
stopifnot(file.copy("replay/jobs/piece-3.rds", "incoming/first"))
must_fail(run(offline))
cat(
  "PASS manual and emulated Slurm IDs, missing and duplicate files, replay and pooling\n"
)

# Test the documented transport on identical draws and malformed results.
outsourced <- run(blocks("external-programs.md")[[1]])
stopifnot(
  identical(outsourced$estimate, outsourced$direct),
  identical(outsourced$estimate, sample_draws$estimate)
)
bad <- list(
  command = file.path(R.home("bin"), "Rscript"),
  script = "bad worker.R"
)
for (code in c(
  "quit(status = 2L)",
  "invisible(0)",
  "saveRDS(1:2, commandArgs(TRUE)[2])"
)) {
  writeLines(code, bad$script)
  must_fail(External(list(REPLICATION = 1L), 1:3, bad))
}
cat("PASS external R process, nonzero exit, missing and malformed output\n")

# The true crossing is available independently from the normal power curve.
search_blocks <- blocks("simsolve.md", "r-power-analysis")
bracket <- run(search_blocks[[1]])
solved <- run(search_blocks[[2]])
confirmation <- run(search_blocks[[3]])
exact <- ((qnorm(0.95) + qnorm(0.8)) / 0.4)^2
stopifnot(
  bracket$value[1] < 0.8,
  bracket$value[2] > 0.8,
  abs(solved$root - exact) < 1,
  all(solved$tab$x == round(solved$tab$x)),
  38 %in% confirmation$n,
  39 %in% confirmation$n,
  confirmation$power[confirmation$n == 38] < 0.8,
  confirmation$power[confirmation$n == 39] > 0.8
)
cat("PASS SimSolve and independent integer power check\n")
