# From the repository root: Rscript --vanilla tests/package-development.R
# All package sources, build products and installed files are temporary.
run_example <- function() {
  reference <- file.path(
    "plugins", "r-package-development", "skills", "r-package-engineering",
    "references", "worked-package.md"
  )
  example <- c(readLines(reference), readLines(file.path(dirname(reference), "result-interfaces.md")))

  file_block <- function(path) {
    heading <- match(paste0("### `", path, "`"), example)
    if (is.na(heading)) stop("Missing example file: ", path)

    after_heading <- example[seq.int(heading + 1L, length(example))]
    next_heading <- which(startsWith(after_heading, "### "))[1L]
    fences <- which(startsWith(after_heading, "```"))
    if (length(fences) < 2L ||
        (!is.na(next_heading) && next_heading < fences[1L])) {
      stop("Missing fenced block for ", path)
    }

    after_heading[seq.int(fences[1L] + 1L, fences[2L] - 1L)]
  }

  # Exercise the independent modeling example without adding it to the package.
  fits <- new.env(parent = baseenv())
  eval(parse(text = file_block("R/fit-comparison.R")), envir = fits)
  first <- list(converged = TRUE, fitted = c(a = 3, b = 5))
  second <- list(converged = TRUE, fitted = c(a = 2, b = 7))
  testthat::expect_identical(fits$compare(first, second), c(a = 1, b = -2))
  for (status in list(FALSE, NA, NULL)) {
    failed <- second
    failed$converged <- status
    testthat::expect_error(fits$model_fit(failed), "Convergence")
    testthat::expect_error(fits$compare(first, failed), "Convergence")
    testthat::expect_error(fits$compare(failed, first), "Convergence")
  }
  second$fitted <- rev(second$fitted)
  testthat::expect_identical(fits$model_fit(second), c(b = 7, a = 2))
  testthat::expect_error(fits$compare(first, second), "observation IDs")
  for (ids in list(NULL, c("a", "a"), c("a", ""), c("a", NA))) {
    names(first$fitted) <- ids
    testthat::expect_error(fits$compare(first, first), "observation IDs")
  }

  scratch <- tempfile("r-package-development-")
  dir.create(scratch)
  original <- setwd(scratch)
  on.exit({
    setwd(original)
    unlink(scratch, recursive = TRUE)
  })

  pkg <- "observedsummary"
  paths <- c(
    "DESCRIPTION", "R/median-observed.R", "R/location.R", "tests/testthat.R",
    "tests/testthat/test-median-observed.R"
  )
  for (path in paths) {
    destination <- file.path(pkg, path)
    dir.create(dirname(destination), recursive = TRUE, showWarnings = FALSE)
    writeLines(file_block(path), destination)
  }

  roxygen2::roxygenize(pkg)
  stopifnot(
    "export(median_observed)" %in% readLines(file.path(pkg, "NAMESPACE")),
    file.exists(file.path(pkg, "man", "median_observed.Rd"))
  )
  testthat::test_local(pkg)

  executables <- Sys.which(c("R", "Rscript"))
  if (any(!nzchar(executables))) stop("R and Rscript must be on PATH")
  r <- executables[["R"]]
  version <- read.dcf(file.path(pkg, "DESCRIPTION"), fields = "Version")[1L, "Version"]
  tarball <- paste0(pkg, "_", version, ".tar.gz")
  stopifnot(system2(r, c("CMD", "build", pkg)) == 0L, file.exists(tarball))

  archive <- utils::untar(tarball, list = TRUE)
  stopifnot(all(file.path(pkg, c(paths, "man/median_observed.Rd", "NAMESPACE")) %in% archive))

  status <- system2(r, c("CMD", "check", "--no-manual", tarball))
  check_dir <- paste0(pkg, ".Rcheck")
  log <- file.path(check_dir, "00check.log")
  if (status != 0L || !file.exists(log) || !"Status: OK" %in% readLines(log)) {
    transcripts <- file.path(check_dir, c(
      "00check.log", "00install.out", paste0(pkg, "-Ex.Rout.fail"),
      "tests/testthat.Rout.fail"
    ))
    for (transcript in transcripts[file.exists(transcripts)]) {
      message(transcript)
      writeLines(readLines(transcript, warn = FALSE))
    }
    stop("Source tarball check failed")
  }
  stopifnot(
    file.exists(file.path(check_dir, paste0(pkg, "-Ex.Rout"))),
    file.exists(file.path(check_dir, "tests", "testthat.Rout"))
  )

  writeLines(c(
    'loadNamespace("observedsummary", lib.loc = "observedsummary.Rcheck")',
    'stopifnot(setequal(getNamespaceExports("observedsummary"), c("median_observed", "fit_location")))',
    'stopifnot(identical(observedsummary::median_observed(c(2, NA, 8)), 5))',
    'stopifnot(identical(observedsummary::median_observed(numeric()), NA_real_))',
    'stopifnot(identical(observedsummary::median_observed(c(x = 4L, y = 2L)), 3))',
    'fit <- observedsummary::fit_location(c(1.234567, NA, 3.765432))',
    'before <- serialize(fit, NULL)',
    'lines <- utils::capture.output(result <- withVisible(print(fit, digits = 2)))',
    'stopifnot(length(lines) == 1, grepl("2 of 3", lines), !result$visible, identical(result$value, fit))',
    'stopifnot(identical(serialize(fit, NULL), before))',
    'stopifnot(identical(stats::coef(fit), c("(Intercept)" = (1.234567 + 3.765432) / 2)))',
    'empty <- observedsummary::fit_location(c(NA_real_, NaN))',
    'stopifnot(is.na(stats::coef(empty)), grepl("unavailable", utils::capture.output(print(empty))))',
    'stopifnot(inherits(try(print(fit, digitss = 2), silent = TRUE), "try-error"))',
    'stopifnot(!"package:observedsummary" %in% search())'
  ), "installed-example.R")
  rscript <- executables[["Rscript"]]
  stopifnot(system2(rscript, c("--vanilla", "--default-packages=NULL", "installed-example.R")) == 0L)

  message("Documented package built, checked and exercised from its installed namespace.")
}

run_example()
