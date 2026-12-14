# Run with Rscript --vanilla plugins/r-data-wrangling/tests/audit.R.
# Replay the published example in a fresh environment using only synthetic data.
options(warn = 2)

script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
reference <- file.path(
  dirname(script), "..", "skills", "r-data-quality-audit", "references", "survey-audit.md"
)
lines <- readLines(reference)
fences <- which(lines %in% c("```r", "```"))
starts <- fences[seq.int(1L, length(fences), by = 2L)]
ends <- fences[seq.int(2L, length(fences), by = 2L)]
stopifnot(
  length(starts) == length(ends),
  all(lines[starts] == "```r"),
  all(lines[ends] == "```")
)

blocks <- Map(function(start, end) {
  parse(text = lines[seq.int(start + 1L, end - 1L)])
}, starts, ends)

replay <- function(extra_code = NULL) {
  example <- new.env()
  for (block in seq_along(blocks)) {
    eval(blocks[[block]], envir = example)
    if (block == 1L && !is.null(extra_code)) {
      example$valid_codes <- c(example$valid_codes, extra_code)
    }
  }
  example
}

example <- replay()
with(example, {
  stopifnot(
    nrow(responses) == 10L,
    n_distinct(responses$participant, na.rm = TRUE) == 6L,
    n_distinct(responses$participant, responses$wave, na.rm = TRUE) == 7L,
    identical(missing_keys$source_row, 7L),
    identical(unexpected_waves$source_row, 6L),
    identical(unexpected_waves$wave, 3L),
    identical(submission_counts$valid_keys, 6L),
    identical(exact_repeats$source_row, c(1L, 3L)),
    identical(repeated_keys$participant, c("A01", "A02")),
    identical(repeated_keys$wave, c(1L, 1L)),
    identical(repeated_keys$records, c(2L, 2L)),
    identical(repeated_keys$versions, c(1L, 2L)),
    identical(repeated_keys$source_rows, list(c(1L, 3L), c(4L, 5L)))
  )

  stopifnot(
    nrow(item_audit) == 40L,
    sum(item_audit$shown) == 32L,
    identical(item_findings$source_row, c(5L, 10L)),
    identical(item_findings$item, c("q2", "q1")),
    identical(item_findings$code, c(8, 3)),
    identical(item_findings$status, c("unexpected_code", "unexpected_on_skip")),
    identical(item_summary$eligible, rep(8L, 4L)),
    identical(item_summary$blank, c(1L, 1L, 2L, 1L)),
    identical(item_summary$no_answer, c(0L, 0L, 0L, 1L)),
    identical(item_summary$unexpected_code, c(0L, 1L, 0L, 0L)),
    sum(item_audit$status == "expected_skip") == 7L
  )

  stopifnot(
    identical(pattern_review$source_row, seq_len(nrow(responses))),
    identical(pattern_review$eligible_items, c(4L, 4L, 4L, 4L, 4L, 4L, 4L, 0L, 4L, 0L)),
    identical(pattern_review$usable_items, c(4, 4, 4, 4, 2, 0, 4, 0, 3, 0)),
    identical(pattern_review$longest_run, c(1L, 1L, 1L, 4L, 1L, NA_integer_, 1L,
                                            NA_integer_, 2L, NA_integer_)),
    identical(select(submissions, all_of(names(responses))), responses),
    identical(responses$q2[5], 8),
    identical(responses$q4[5], 99)
  )
})

# One submission has both an invalid item and a conflicting version.
# Accepting code 8 changes item eligibility for scoring, not submission history.
expanded <- replay(8)
conflict <- subset(example$repeated_keys, versions > 1L)
stopifnot(
  5L %in% unlist(conflict$source_rows),
  identical(expanded$item_findings$source_row, 10L),
  identical(expanded$repeated_keys, example$repeated_keys),
  identical(expanded$submission_counts, example$submission_counts),
  identical(expanded$item_summary$eligible, example$item_summary$eligible),
  identical(expanded$item_summary$no_answer, example$item_summary$no_answer),
  identical(expanded$item_summary$blank, example$item_summary$blank),
  sum(expanded$item_summary$unexpected_code) == 0L,
  identical(which(expanded$item_audit$status != example$item_audit$status),
            which(example$item_audit$status == "unexpected_code")),
  identical(expanded$pattern_review$usable_items - example$pattern_review$usable_items,
            as.numeric(seq_len(nrow(example$responses)) == 5L))
)

cat("PASS: keys, overlapping findings, source preservation and dictionary edit\n")
