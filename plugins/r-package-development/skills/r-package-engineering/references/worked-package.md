# A minimal package with an explicit missing-value contract

Use an empty package directory called `observedsummary`. Create the files below. The package uses synthetic vectors, with roxygen2 for development and testthat for tests.

### `DESCRIPTION`

```text
Package: observedsummary
Title: Summarise Observed Numeric Values
Version: 0.0.1
Authors@R: person("Example", "Maintainer", email = "maintainer@example.org",
    role = c("aut", "cre"))
Description: Computes the median of observed numeric values with explicit
    behavior for empty or entirely missing vectors.
License: GPL-3
Encoding: UTF-8
Imports:
    stats
Suggests:
    testthat (>= 3.0.0)
Config/testthat/edition: 3
```

### `R/median-observed.R`

The API accepts plain integer and double vectors, including named vectors. It omits missing values and returns a length-one double even for integer inputs. Rejecting invalid types or infinities at the boundary protects callers from an unintended calculation.

```r
#' Median of observed values
#'
#' @param x A numeric vector, optionally named. Missing values (including
#'   NaN) are omitted. Infinite values are rejected.
#' @return A length-one double. Returns NA_real_ when no values remain.
#' @export
#' @examples
#' median_observed(c(2, NA, 8))
median_observed <- function(x) {
  if (!is.vector(x, mode = "numeric") || any(is.infinite(x))) {
    stop("x must be a numeric vector without infinite values.", call. = FALSE)
  }

  as.double(stats::median(x, na.rm = TRUE))
}
```

For an optional fitted object with registered S3 methods add [the location file](result-interfaces.md#optional-extension-to-the-worked-package) before generating documentation.

From the package root, generate the help and namespace, then run the public example interactively. The example returns `5`.

```r
roxygen2::roxygenize()
pkgload::load_all(export_all = FALSE)
observedsummary::median_observed(c(2, NA, 8))
```

### `tests/testthat.R`

```r
library(testthat)
library(observedsummary)

test_check("observedsummary")
```

### `tests/testthat/test-median-observed.R`

```r
test_that("median uses observed values and returns a double", {
  expect_identical(observedsummary::median_observed(c(2, NA, 8)), 5)
  expect_identical(
    observedsummary::median_observed(c(a = 3L, b = 1L, c = 8L)),
    3
  )
})

test_that("no observations yield a typed missing value", {
  expect_identical(observedsummary::median_observed(numeric()), NA_real_)
  expect_identical(observedsummary::median_observed(c(NA_real_, NaN)), NA_real_)
})

test_that("ambiguous or invalid input is rejected", {
  expect_error(observedsummary::median_observed("5"), "numeric vector")
  expect_error(observedsummary::median_observed(matrix(5)), "numeric vector")
  expect_error(observedsummary::median_observed(c(5, Inf)), "infinite values")
})
```

Run `testthat::test_local()` from the package root to iterate. For an installation check, follow the [tarball workflow](build-and-release.md) with package name `observedsummary` and version `0.0.1`.

## Inspect separately if a check fails

Read the generated `NAMESPACE` and `man/median_observed.Rd` if the function is unavailable or help differs from the code. Review the installed test or example transcript if the source call passes but the check fails. For numerical disagreements, compare the effective observed count and the type of the returned value. Those diagnostics belong with the failing case or its regression test. If callers need the observed count to interpret a real result, expose it through the documented API or display it alongside the analysis.

## Sharing a convergence check

This independent base R example belongs to a hypothetical modeling package. Keep it separate from `observedsummary`. Its fitter supplies a scalar logical convergence flag and fitted values on one response scale, named by unique observation IDs. The public calls below require confirmed convergence. Only the paired difference requires identical observations in the same order. Equal vector lengths would allow silent misalignment.

### `R/fit-comparison.R`

```r
check_convergence <- function(fit) {
  if (!isTRUE(fit[["converged"]])) {
    stop("Convergence was not confirmed.", call. = FALSE)
  }
}

model_fit <- function(fit) {
  check_convergence(fit)
  fit[["fitted"]]
}

compare <- function(first, second) {
  x <- model_fit(first)
  y <- model_fit(second)
  ids <- names(x)
  if (
    is.null(ids) ||
      anyNA(ids) ||
      any(ids == "") ||
      anyDuplicated(ids) ||
      !identical(ids, names(y))
  ) {
    stop("Expected the same unique observation IDs in order.", call. = FALSE)
  }
  x - y
}
```

```r
first <- list(converged = TRUE, fitted = c(a = 3, b = 5))
second <- list(converged = TRUE, fitted = c(a = 2, b = 7))
compare(first, second)
```

The differences are `a = 1` and `b = -2`. Here `compare()` inherits the check through `model_fit()`. Keep `check_convergence()` internal so that both paths can evolve together. If callers need to inspect failed fits, provide a diagnostic accessor that reports status without aborting. For an external fitter, obtain status and values through its documented interface.
