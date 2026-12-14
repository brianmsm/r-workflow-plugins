# Each invocation starts a clean search path. The probe must never run the analysis.
checker <- "plugins/r-analytic-core/skills/r-analytic-coding-principles/scripts/review-bindings.R"
path <- tempfile("binding case ", fileext = ".R")
marker <- tempfile()
check <- function(
  code,
  expected = character(),
  status = as.integer(length(expected) > 0)
) {
  writeLines(code, path)
  out <- suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", checker, shQuote(path)),
    stdout = TRUE,
    stderr = TRUE
  ))
  exit <- attr(out, "status")
  if (is.null(exit)) {
    exit <- 0L
  }
  findings <- substring(
    out[startsWith(out, paste0(path, ":"))],
    nchar(path) + 2
  )
  if (exit != status || !identical(findings, expected)) {
    stop(paste(c(code, out), collapse = "\n"))
  }
  stopifnot(identical(readLines(path), code), !file.exists(marker))
}

check(c("# stats::lm()", "'stats::lm'", "stats:::lm", "stop('not run')"))
check(c("x = 1", "stats::lm(y ~ x)"), "2 [same] stats::lm via package:stats")
check(c("lm <- function(...) NULL", "stats::lm(x)"), "2 [manual] stats::lm")
check(
  "f <- function(lm) stats::lm(x)",
  "1 [manual] stats::lm (nested, same on search path) via package:stats"
)
check(
  "with(df, stats::lm(x))",
  "1 [manual] stats::lm (nested, same on search path) via package:stats"
)
check(c("if (ok) library(stats)", "stats::lm(x)"), "2 [manual] stats::lm")
check(
  c("library(pkg, character.only = TRUE)", "stats::lm(x)"),
  "2 [manual] stats::lm"
)
check(c("detach('package:stats')", "stats::lm(x)"), "2 [manual] stats::lm")
side_effect <- sprintf("file.create('%s')", marker)
check(c(side_effect, "stats::lm(x)"), "2 [same] stats::lm via package:stats")
check(
  c(sprintf("library(stats, exclude = %s)", side_effect), "stats::lm(x)"),
  "2 [manual] stats::lm"
)
check(c("library(noSuchPackageForBindingTest)", "stats::lm(x)"), status = 2L)
check("stats::lm(", status = 2L)
check(
  c("stats::lm(y ~ x)", "library(noSuchPackageForBindingTest)"),
  "1 [same] stats::lm via package:stats"
)
check(c("source('unknown.R')", "stats::lm(x)"), "2 [manual] stats::lm")
check(
  c("conflictRules('stats', exclude = 'lm')", "stats::lm(x)"),
  "2 [manual] stats::lm"
)
check(
  c("library(stats, lib.loc = 'untrusted')", "stats::lm(x)"),
  "2 [manual] stats::lm"
)
check(
  c(sprintf("library(%s)", side_effect), "stats::lm(x)"),
  "2 [manual] stats::lm"
)
if (requireNamespace("dplyr", quietly = TRUE)) {
  check(
    c(
      "tibble::tibble()",
      "suppressPackageStartupMessages(library(dplyr))",
      "x <- tibble::tibble(a = 1)",
      "stats::filter(x)"
    ),
    c(
      "3 [same] tibble::tibble via package:dplyr",
      "4 [different] stats::filter via package:dplyr"
    )
  )
  check("tibble::tibble()")
  check(c("library(dplyr, include.only = 'mutate')", "dplyr::select(x)"))
  check(
    c(
      "base::suppressPackageStartupMessages(base::library('dplyr'))",
      "tibble::tibble()"
    ),
    "2 [same] tibble::tibble via package:dplyr"
  )
  check(
    c("library(dplyr)", "stats::filter(x)"),
    "2 [different] stats::filter via package:dplyr",
    0L
  )
  check(
    c("library(dplyr)", "dplyr::mutate(x, y = tibble::tibble())"),
    c(
      "2 [same] dplyr::mutate via package:dplyr",
      "2 [manual] tibble::tibble (nested, same on search path) via package:dplyr"
    )
  )
  if (requireNamespace("MASS", quietly = TRUE)) {
    check(
      c(
        "library(dplyr)",
        "library(MASS, exclude = 'select')",
        "MASS::select(x)"
      ),
      "3 [different] MASS::select via package:dplyr",
      0L
    )
  }
}
if (requireNamespace("metafor", quietly = TRUE)) {
  check(
    c(
      "metadat::dat.molloy2014; library(metafor)",
      "d <- metadat::dat.molloy2014 |> head()"
    ),
    "2 [same] metadat::dat.molloy2014 via package:metadat"
  )
}
unlink(path)
