# Run from the repository root with renv and jsonlite available.
stopifnot(requireNamespace("renv", quietly = TRUE),
          requireNamespace("jsonlite", quietly = TRUE))

skills <- "plugins/r-research-projects/skills"
r_blocks <- function(path) {
  lines <- readLines(file.path(skills, path))
  starts <- which(lines == "```r")
  ends <- which(lines == "```")
  lapply(starts, function(start) lines[seq.int(start + 1L, min(ends[ends > start]) - 1L)])
}

planning <- r_blocks("r-analysis-planning/references/question-to-analysis.md")
study <- new.env()
invisible(capture.output(for (block in planning) eval(parse(text = block), study)))
with(study, {
  follow_up <- table(cohort$attended, is.na(cohort$score_week6))
  stopifnot(
    nrow(cohort) == 120L,
    nrow(responders) == 105L,
    nobs(attendance_fit) == 105L,
    identical(as.integer(follow_up[, "TRUE"]), c(3L, 12L))
  )

  # Recover the adjustment independently by removing the linear baseline
  # component from the outcome and the attendance indicator.
  centered_baseline <- responders$baseline - mean(responders$baseline)
  centered_attendance <- responders$attended - mean(responders$attended)
  centered_score <- responders$score_week6 - mean(responders$score_week6)
  attendance_residual <- centered_attendance -
    centered_baseline * sum(centered_baseline * centered_attendance) / sum(centered_baseline^2)
  adjusted_difference <- sum(attendance_residual * centered_score) / sum(attendance_residual^2)
  stopifnot(isTRUE(all.equal(unname(coef(attendance_fit)["attended"]), adjusted_difference)))
  cat(sprintf("Planning: %d of %d observed, mean %.3f, adjusted difference %.3f points.\n",
              nrow(responders), nrow(cohort), mean(responders$score_week6), adjusted_difference))
})

check_handoff <- function() {
  sandbox <- tempfile("research-projects-")
  dir.create(sandbox)
  original <- getwd()
  on.exit({
    setwd(original)
    unlink(sandbox, recursive = TRUE)
  })

  handoff <- r_blocks("r-research-project-handoff/references/renv-handoff.md")
  author <- file.path(sandbox, "author")
  recipient <- file.path(sandbox, "recipient")
  dir.create(author)
  dir.create(recipient)
  dir.create(file.path(recipient, "renv"))
  libraries <- unique(dirname(c(find.package("renv"), find.package("jsonlite"))))

  # Each child starts without an inherited active project or personal profile.
  Sys.unsetenv(c("R_PROFILE_USER", "RENV_PROJECT"))
  Sys.setenv(RENV_PATHS_ROOT = file.path(sandbox, "renv"),
             RENV_CONFIG_USER_PROFILE = "FALSE",
             R_LIBS = paste(libraries, collapse = .Platform$path.sep))
  rscript <- file.path(R.home("bin"), "Rscript")
  writeLines(handoff[[1]], file.path(author, "analysis.R"))

  setwd(author)
  # Hydrate from installed packages to seed the temporary cache without an
  # external install. This bootstrap belongs to the test, not the analysis.
  seed_cache <- paste(
    'options(repos = c(CRAN = "https://cloud.r-project.org",',
    '                  RSPM = "https://packagemanager.posit.co/cran/latest"));',
    'sources <- .libPaths(); renv::init(bare = TRUE, restart = FALSE);',
    'renv::hydrate(packages = "jsonlite", sources = sources, prompt = FALSE);',
    'renv::snapshot(prompt = FALSE); stopifnot(renv::status()$synchronized);',
    'source("analysis.R")'
  )
  stopifnot(system2(rscript, c("--vanilla", "-e", shQuote(seed_cache))) == 0L)
  lockfile <- renv::lockfile_read("renv.lock")
  stopifnot(identical(lockfile$Packages$jsonlite$Version,
                      as.character(packageVersion("jsonlite"))))

  stopifnot(
    file.copy(c(".Rprofile", "renv.lock", "analysis.R"), recipient),
    file.copy(c("renv/activate.R", "renv/settings.json"), file.path(recipient, "renv"))
  )
  # Seed only the environment manager. The library used by the recipient
  # still has to restore the analysis dependency from the lockfile.
  recipient_library <- renv::paths$library(project = recipient)
  dir.create(recipient_library, recursive = TRUE)
  stopifnot(file.copy(find.package("renv"), recipient_library, recursive = TRUE))
  setwd(recipient)
  startup_flags <- c("--no-site-file", "--no-environ")
  restore <- c(
    'stopifnot(identical(normalizePath(renv::project()), normalizePath(getwd())))',
    'stopifnot(!dir.exists(file.path(renv::paths$library(), "jsonlite")))',
    handoff[[2]],
    'stopifnot(renv::status()$synchronized)',
    'stopifnot(dir.exists(file.path(renv::paths$library(), "jsonlite")))',
    handoff[[3]]
  )
  writeLines(restore, "verify-restore.R")
  stopifnot(system2(rscript, c(startup_flags, "verify-restore.R")) == 0L)
  artifact <- "ozone-summary.json"
  restored <- jsonlite::read_json(artifact)
  stopifnot(identical(restored, jsonlite::read_json(file.path(author, artifact))),
            restored$observed_days == 116L,
            abs(restored$mean_ozone_ppb - 4887 / 116) < 0.00005)
  unlink(artifact)
  stopifnot(system2(rscript, c(startup_flags, "analysis.R")) == 0L,
            identical(jsonlite::read_json(artifact), restored),
            identical(tools::md5sum("renv.lock")[[1L]],
                      tools::md5sum(file.path(author, "renv.lock"))[[1L]]))
  cat(sprintf("Handoff: fresh project restored jsonlite %s and reran to mean %.4f ppb (n = %d).\n",
              lockfile$Packages$jsonlite$Version, restored$mean_ozone_ppb, restored$observed_days))
}

check_handoff()
