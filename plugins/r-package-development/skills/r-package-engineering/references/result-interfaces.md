# Design the call and the result together

Start with two examples from the caller's side: what a person should see after one call, and how another function should obtain a specific value without parsing that display. Check an existing downstream use before changing either.

## Public arguments

- Require inputs and choices with no defensible default. Name important choices such as scale, missingness and interval method. Move presentation options to the display method. Give coherent advanced controls their own validated object only if they form a real group. An arbitrary argument limit can hide essential assumptions.
- Preserve established names, positional calls, output classes and defaults. Check omitted, explicit and obsolete options. Avoid ambiguous partial matches. For a breaking change, test migration and document what changed.
- Add `...` for a generic contract or a named downstream operation. Document its destination and conflicts, place exact-name options after it when appropriate, and reject unused arguments where compatible. A typo must not quietly select the default method. For intentionally empty dots consider [rlang's check](https://rlang.r-lib.org/reference/check_dots_empty.html) if already available. Do not send the same dots indiscriminately to a fitter and a plotting function.

## Decide where information belongs

| Need | Design |
| --- | --- |
| A small rectangular result | Return a typed vector or table with meaningful names. Avoid a class solely for decoration. |
| Several related outputs with different shapes | Use a named list with a stable class and constructor when methods add value. Document supported accessors and which components are public. |
| Essential estimate, sample, status or covariance | Store full precision and identifiers as actual components or declared properties. Use formal slots in an existing S4 design, with validity checks and public accessors. Avoid several mutable copies. |
| Ancillary annotations | An attribute can suit optional display metadata. Check subsetting, combination, coercion and serialization. A lost attribute must not silently change the scientific meaning. |
| Expensive or sensitive inputs | Retain only what supported methods need. Document consequences of dropping data. Keep raw records, environments and long calls out of routine displays. |

## Separate estimation from communication

- **Fit once.** Record the target, scale, effective sample and consequential failures. Keep a standardization or back-transformation separate when it only re-expresses the estimate. Transform uncertainty consistently. An operation that changes the fit, sample or identifying assumptions deserves a distinct result and explicit provenance.
A fitted model may support several views. A compact extractor such as `psymetrics::model_fit(fit)` already answers the fit-index question. Show that call directly. Save the result for reuse or export, and add another method only for a distinct operation.

- **Print for orientation.** Show the primary answer, unit, relevant denominator and any problem that invalidates interpretation. Bound long output, say what was omitted and point to the accessor. Round only while displaying and return the input invisibly. Never refit, mutate or conceal a failed estimate while printing.
- **Summarize for inspection.** Add `summary()` when uncertainty, diagnostics or comparisons earn a second view. Return a reusable object, with its own print method if needed. Keep costly refits or simulations explicit. Do not add a summary that just repeats the default display.
- **Extract for reuse.** Use compatible generics such as `coef()`, `vcov()`, `predict()` and `confint()` when their semantics fit. Expose diagnostics separately. Preserve names, type, scale and dimensions even for a single term. Test dispatch from an installed namespace, narrow displays, missing values and the absence of side effects.

See [Advanced R on S3](https://adv-r.hadley.nz/s3.html), [print](https://stat.ethz.ch/R-manual/R-devel/library/base/html/print.html) and [summary](https://stat.ethz.ch/R-manual/R-devel/library/base/html/summary.html).

## Optional extension to the worked package

Add this file to [observedsummary](worked-package.md) before generating documentation. The scalar function keeps its original contract. This separate result serves callers who also need coverage. A second summary would add little here.

### `R/location.R`

```r
#' Fit a constant by minimizing absolute deviations
#'
#' @param x A numeric vector as for [median_observed()].
#' @return An observed_location object. Use coef() for the unrounded
#'   intercept. With no observations the estimate is missing.
#' @export
#' @examples
#' fit_location(c(1, NA, 3))
fit_location <- function(x) {
  estimate <- median_observed(x)
  structure(
    list(estimate = estimate, used = sum(!is.na(x)), total = length(x)),
    class = "observed_location"
  )
}

#' @export
print.observed_location <- function(x, ..., digits = 3) {
  if (...length()) {
    stop("Unused print arguments.")
  }
  value <- if (x$used) format(x$estimate, digits = digits) else "unavailable"
  cat("Median:", value, " | Observed:", x$used, "of", x$total, "\n")
  invisible(x)
}

#' @importFrom stats coef
#' @export
coef.observed_location <- function(object, ...) {
  if (...length()) {
    stop("Unused coefficient arguments.")
  }
  c("(Intercept)" = object$estimate)
}
```
