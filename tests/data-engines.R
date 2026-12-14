# Run from the repository root with Rscript --vanilla tests/data-engines.R.
# Replay the skill's examples on tiny, synthetic inputs. No performance claims.
options(warn = 2)
references <- "plugins/r-data-wrangling/skills/r-data-transform-and-integrate/references"
blocks <- function(file) {
  lines <- readLines(file.path(references, file))
  Map(function(start, end) {
    parse(text = lines[seq.int(start + 1L, end - 1L)])
  }, which(lines == "```r"), which(lines == "```"))
}

joins <- blocks("joins-and-binding.md")
execution <- blocks("table-execution.md")
stopifnot(length(execution) == 5L)
suppressPackageStartupMessages(eval(joins[[1L]]))
# Distinguish a missing attribute on a matched key from a missing match.
registry$group[2] <- NA_character_
visits <- visits[c(4, 2, 1, 5, 3), ]
before <- list(visits = visits, registry = registry)
check_join <- function(x) {
  stopifnot(
    nrow(x) == 5L,
    identical(x$record_id, c("0100", "0007", "0007", NA, "0042")),
    identical(x$occasion, c(1L, 2L, 1L, 1L, 1L)),
    identical(x$group, c(NA, "A", "A", NA, NA)),
    identical(which(x$registry_match), c(2L, 3L, 5L))
  )
}
eval(joins[[3L]])
check_join(integrated)
stopifnot(nrow(unmatched_visits) == 2L, nrow(unused_registry) == 2L)
eval(execution[[1L]])
check_join(integrated)
suppressPackageStartupMessages(eval(execution[[2L]]))
check_join(integrated)
stopifnot(identical(before, list(visits = visits, registry = registry)))
source_table <- as.data.table(visits)
working <- copy(source_table)
setorder(working, record_id)
working[, derived := occasion + 1L]
stopifnot(identical(as.data.frame(source_table), as.data.frame(before$visits)))

# Global lookup uniqueness is stricter than dplyr's matched-key constraint.
registry <- bind_rows(registry, registry[3, ])
eval(joins[[2L]])
eval(joins[[3L]])
stopifnot(identical(registry_key_duplicates$record_id, "0999"))
registry <- before$registry
message("Local lookup, coverage, unused duplicates and source preservation passed")

check_disk <- function() {
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  on.exit(DBI::dbDisconnect(con))
  path <- tempfile(fileext = ".parquet")
  registry_path <- tempfile(fileext = ".parquet")
  arrow::write_parquet(transform(registry, registry_match = TRUE), registry_path)
  rows <- transform(
    as.data.frame(before$visits),
    visit_id = seq_len(5L),
    eligible = c(TRUE, TRUE, TRUE, NA, TRUE),
    score = c(4, 2, 4, 11, NA_real_)
  )
  arrow::write_parquet(rows, path)
  visits <- arrow::open_dataset(path)
  lookup <- arrow::open_dataset(registry_path)
  # The fixture has five rows and unique complete lookup keys.
  joined <- visits |>
    left_join(lookup |> filter(!is.na(record_id)), by = "record_id") |>
    arrange(visit_id) |>
    collect()
  check_join(joined)
  check_join(DBI::dbGetQuery(
    con,
    "SELECT * FROM read_parquet(?) v LEFT JOIN read_parquet(?) r USING (record_id)
     ORDER BY visit_id",
    params = list(path, registry_path)
  ))

  # A rejected window function must not trigger unbounded collection.
  unsupported <- tryCatch(
    visits |> arrange(visit_id) |> mutate(bucket = ntile(score, 2L)) |> collect(),
    error = identity
  )
  if (inherits(unsupported, "error")) {
    stopifnot(grepl("not supported", conditionMessage(unsupported), ignore.case = TRUE))
    message("Arrow rejected ntile as expected, testing the SQL alternative")
  } else {
    stopifnot(identical(unsupported$bucket, ntile(rows$score, 2L)))
    message("Installed Arrow supports ntile, rejection case not exercised")
  }
  eval(execution[[5L]])
  stopifnot(
    inherits(eligible_scores, "tbl_sql"), inherits(ranked, "tbl_sql"),
    identical(as.integer(bucket_counts$bucket), 1:2),
    identical(as.integer(bucket_counts$n), c(2L, 1L))
  )
  # Only this fixture returns individual rows. A tie straddles the bucket boundary.
  invisible(gc())
  ordered <- ranked |> arrange(visit_id) |> collect()
  stopifnot(
    identical(ordered$visit_id, 1:3),
    identical(as.integer(ordered$bucket), c(1L, 1L, 2L)),
    isTRUE(all.equal(ordered$bucket, ntile(rows$score[1:3], 2L))),
    DBI::dbIsValid(con)
  )

  DBI::dbWriteTable(con, "observations", rows)
  observations <- tbl(con, "observations")
  study_score <- function(x) x / 2
  failed <- tryCatch(
    observations |> mutate(scaled = study_score(score)) |> collect(),
    error = identity
  )
  stopifnot(inherits(failed, "error"), grepl("study_score", conditionMessage(failed)))
  reduced <- observations |>
    filter(eligible) |>
    summarise(average = mean(score, na.rm = TRUE)) |>
    collect()
  stopifnot(nrow(reduced) == 1L, study_score(reduced$average) == 5 / 3)
  message("Parquet joins, SQL window and dbplyr fallback passed")

  check_summary <- function(input, counts, average) {
    path <- tempfile(fileext = ".parquet")
    arrow::write_parquet(input, path)
    for (i in 3:4) {
      eval(execution[[i]])
      stopifnot(
        nrow(result) == 1L, result$records == counts[1], result$observed == counts[2]
      )
      if (counts[2] == 0L) {
        stopifnot(is.na(result$average))
      } else {
        stopifnot(isTRUE(all.equal(result$average, average, tolerance = 1e-12)))
      }
    }
  }
  check_summary(rows, c(4, 3), 10 / 3)
  mixed_missing <- rows
  mixed_missing$score[1] <- NaN
  check_summary(mixed_missing, c(4, 2), 3)
  check_summary(transform(rows, score = NA_real_), c(4, 0), NA_real_)
  check_summary(transform(rows, score = NaN), c(4, 0), NA_real_)
  check_summary(transform(rows, eligible = FALSE), c(0, 0), NA_real_)
  message("One-row Arrow and DuckDB results passed, including empty, null and NaN scores")
}
check_disk()
