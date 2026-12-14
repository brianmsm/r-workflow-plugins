# Table style and execution

A dplyr pipeline can run in R, Arrow or a database. Parquet is a storage format. Choose syntax for the researcher and execution for the operation. If present, read the `research-settings-v1` block in project-root `RESEARCH.md` and apply `RESEARCH.local.md` overrides per field. Shared `style-policy: require` protects both style fields. An explicit task exception applies only in its stated scope.

- `table-style` can be `tidyverse`, `base`, `data.table` or `neutral` (no dialect preference).
- `engine` can be `auto`, `memory`, `arrow` or `duckdb`. Honor a feasible preference. Neither setting authorizes installation, data movement or a rewrite.

## In-memory joins

Use the [visits and registry inputs](joins-and-binding.md#check-identity-and-coverage-separately) and the same rule as the dplyr example. Keep all visits, never match missing IDs, and check uniqueness of complete registry IDs **before** the join, including unused IDs. The expected result has five rows and three matches. Count matches with a marker even if `group` can itself be missing.

**Base R** works for a simple one-column lookup after that check. The logical marker here uses `FALSE` for unmatched rows. The joins below use missing markers instead. Count `TRUE` values in either case. [match()](https://stat.ethz.ch/R-manual/R-devel/library/base/html/match.html) returns only the first hit. A logical row index containing `NA` creates unknown rows, so use `which(eligible)` for confirmed eligibility.

```r
position <- match(visits$record_id, registry$record_id, incomparables = NA)
integrated <- visits
integrated$group <- registry$group[position]
integrated$registry_match <- !is.na(position)
```

**data.table** suits repeated joins, grouped summaries and updates when the working set fits in RAM. Use `as.data.table()` to convert a data frame without changing the source. When starting from a shared data.table, budget for [copy()](https://rdatatable.gitlab.io/data.table/reference/copy.html) before `:=`, `setkey()`, `setorder()` or other by-reference edits. Plain assignment can leave two names for one table.

```r
library(data.table)

lookup <- as.data.table(registry)
lookup <- lookup[!is.na(record_id)]
lookup[, registry_match := TRUE]
integrated <- lookup[as.data.table(visits), on = "record_id"]
```

Here `x[i]` keeps the visits in `i`. Missing keys can match in data.table and [local dplyr](https://dplyr.tidyverse.org/reference/mutate-joins.html). Exclude incomplete keys from the lookup only, or use dplyr's `na_matches = "never"`. Retain missing rows in coverage checks. For composite keys test every component. Ordinary SQL equality already leaves NULLs unmatched.

## Choosing where to run

- Keep a fitting local workflow for ordinary transformations, custom R functions and class-sensitive work. Prefer readable dplyr steps when no style is set. Avoid converting the whole table just to change syntax.
- Estimate peak demand from decoded widths and rows, working copies, join multiplicity, group counts, sort buffers and the final R object. Inspect available RAM, competing jobs, permitted scratch space and free disk. A small input can produce a huge many-to-many join or wide pivot. Check key frequencies before expansion.
- Use an Arrow Dataset for selective scans and supported reductions over Parquet files. Use an existing supported SQL source or consider DuckDB for large joins, sorts and windows. Keep data where permitted. DuckDB [can spill to disk](https://duckdb.org/docs/current/guides/performance/how_to_tune_workloads) even in memory mode. Check the temporary directory and leave room for R. Its [memory limit](https://duckdb.org/docs/current/operations_manual/limits) applies to the buffer manager. The process can use more, and combined blocking operations can still exhaust memory.
- If a run stalls or times out, check whether it is still running before retrying. Inspect the plan, skew and resource pressure. Try a bounded partition or a smaller projection. Avoid repeating a full scan or killing a shared session. Report what completed and what remains uncertain.
- Explain the bottleneck, expected benefit and cost in readability, time, disk or dependencies. Ask for the user's choice before a consequential departure from the agreed approach. Offer a specific option, such as keeping the dplyr script and querying Parquet lazily, or using DuckDB for one join. Keep any pilot distinct from a full result.

### Return a bounded result

Suppose `path` names a local Parquet file with logical `eligible` and numeric `score`. Retain confirmed eligibility and count observed scores. This rule treats both Parquet nulls and floating-point `NaN` scores as missing. Each alternative returns one row to R although the engine may scan the whole file.

In Arrow, turn all missing scores into nulls before averaging. Arrow's `is.na()` recognizes `NaN`, and its mean skips nulls.

```r
library(dplyr)

visits <- arrow::open_dataset(path, format = "parquet")
summary_query <- visits |>
  filter(eligible) |>
  mutate(score = if_else(is.na(score), NA_real_, score)) |>
  summarise(
    records = n(),
    observed = sum(!is.na(score)),
    average = mean(score, na.rm = TRUE)
  )

result <- summary_query |>
  collect()
```

For [DuckDB](https://duckdb.org/docs/current/guides/file_formats/query_parquet), use an authorized connection `con` (for example `DBI::dbConnect(duckdb::duckdb())` for a new local connection). Close connections you open with `DBI::dbDisconnect(con)` after use. Bind the path as a value. Filter `NaN` out of the score aggregates and keep those rows in the eligible count.

```r
result <- DBI::dbGetQuery(
  con,
  "SELECT COUNT(*) AS records,
          COUNT(score) FILTER (WHERE NOT isnan(score)) AS observed,
          AVG(score) FILTER (WHERE NOT isnan(score)) AS average
   FROM read_parquet(?) WHERE eligible",
  params = list(path)
)
```

Check zero eligible rows (`records = 0`) separately from all missing scores (`records > 0` and `observed = 0`). Both examples return one summary row. Without observations, SQL `AVG` returns NULL while R's `mean(..., na.rm = TRUE)` yields `NaN`. If the rule calls for `NA_real_`, set `result$average[result$observed == 0] <- NA_real_`. A grouped result can approach the size of its input. Count rows at the source and estimate the decoded width before calling `collect()` or `dbGetQuery()` on it. A preview or SQL `LIMIT` may still require a full sort or aggregation.

### When a verb fails

Inspect the actual backend and version. An [Arrow Dataset](https://arrow.apache.org/docs/r/articles/data_wrangling.html#handling-unsupported-expressions) may reject an unsupported expression while an in-memory Arrow Table can collect automatically. [dbplyr](https://dbplyr.tidyverse.org/articles/translation-function.html) can pass an unknown function through to SQL. Inspect `show_query()` and execute a small case on the target engine before relying on translation.

If Arrow rejects `ntile()`, the [DuckDB bridge](https://arrow.apache.org/docs/r/reference/to_duckdb.html) can keep the eligible rows lazy and use a [SQL window](https://duckdb.org/docs/current/sql/functions/window_functions). With the same `visits` Dataset, dplyr and `con` as above, assume a unique complete `visit_id`. Here the rule splits observed eligible scores into two buckets, breaking ties by that ID.

```r
eligible_scores <- visits |>
  filter(eligible, !is.na(score)) |>
  select(visit_id, score) |>
  arrow::to_duckdb(con = con)

ranked <- eligible_scores |>
  mutate(bucket = dbplyr::sql("NTILE(2) OVER (ORDER BY score, visit_id)"))

bucket_counts <- ranked |>
  count(bucket) |>
  arrange(bucket) |>
  collect()
```

At most two counts enter R. Rejoin by unique visit ID if the rule retains missing rows. Keep `eligible_scores` and its connection alive through execution. The default registration is temporary and can be removed when its table object is garbage collected. Finish all dependent queries before disconnecting. If the bridge cannot handle the installed versions or types, query the authorized Parquet file directly with equivalent filters and ordering, or perform the R-only step after a reduction proven to fit. Never insert an unbounded `collect()` to silence an error. If exact computation still exceeds resources, surface that limit and the available choices.

Before switching, compare a small adversarial case across implementations. Check retained keys, duplicates, coverage, denominators, missing values, integer precision, text IDs, timestamps and category levels. Define final order explicitly, including ties and missing values. Use a justified tolerance for floating-point summaries. Report where execution changed and what entered R.
