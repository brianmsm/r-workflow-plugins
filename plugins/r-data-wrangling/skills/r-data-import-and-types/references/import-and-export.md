# Import, Identifiers and Export

Read for flat files, spreadsheets, date/locale decisions or derived exports. Examples are synthetic.

## Bounded Reads

Check the authorized files, format, column widths, expected rows, free RAM and space for temporary files. Compressed file size alone cannot establish that the decoded table and working copies fit. For text, project needed columns and limit the first read. When `record_id` must stay text, use the matching reader with a known CSV dialect.

- In base R use `read.csv(path, nrows = 20, colClasses = c(record_id = "character"))`. For a known wide schema supply positional `"NULL"` classes for unwanted columns.
- With data.table use `data.table::fread(file = path, nrows = 20, select = c("record_id", "response"), colClasses = c(record_id = "character"))`.
- With readr use `readr::read_csv(path, n_max = 20, col_select = c(record_id, response), col_types = readr::cols(record_id = readr::col_character()))`.

Check quoting, whitespace and missing tokens against the raw source. A row limit bounds the preview, not necessarily type sampling, decompression or bytes read. Confirm parsing across the intended files before claiming complete coverage.

For Parquet, use `visits <- arrow::open_dataset(path, format = "parquet")` and inspect `visits$schema`. Verify partitions and field types across files. The default may infer from one fragment. Investigate differences before unifying schemas or coercing keys. Filter and select before collecting. A full `read_parquet()` can exhaust memory. Preserve any labels, units and missing reasons separately if a requested conversion cannot represent them.

If the current reader risks a freeze, explain the constraint and ask before a consequential change to storage, dependencies or execution. For large reductions or joins, use `r-data-transform-and-integrate` if available. Keep execution on the source side until the required result fits in R.

See [base text import](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/read.table.html), [fread](https://rdatatable.gitlab.io/data.table/reference/fread.html) and [Arrow schema discovery](https://arrow.apache.org/docs/r/reference/open_dataset.html).

## Delimited Text

### Ordinary CSV Audit

For an ordinary in-memory CSV in a tidyverse workflow, start with `readr::read_csv(path)` when the dictionary allows it. Compare the imported values with the source where a distinction matters. For the [example CSV](../assets/example-responses.csv), the dictionary defines 1–4 as valid responses and 99 as nonresponse. The ordinary read keeps the text IDs and `99`, and the only imported `NA` comes from an empty cell. Run the block beside the example file or use its path.

```r
library(dplyr)

responses <- readr::read_csv("example-responses.csv")

responses_by_status <- responses |>
  mutate(
    status = case_when(
      is.na(response) ~ "Empty cell",
      response == 99 ~ "No response",
      response %in% 1:4 ~ "Valid",
      .default = "Unexpected code"
    )
  ) |>
  count(status)

responses_by_status
```

The summary counts one valid response, one coded nonresponse and one empty cell. The default branch reports unexpected numeric codes when present. The source values remain in `responses`.

### Delimited Formats with Documented Exceptions

A clean `readr::problems()` result only covers reported parsing failures. A numeric conversion can merge distinct long identifiers without a warning. Compare sensitive keys and missing tokens with the source. When digits would be lost, reread the affected column from the original file with `col_types = cols(id = col_character())` after attaching readr. Converting the rounded numbers back to text cannot recover them. Preserve literal missing-value strings separately when the dictionary requires it.

If a modified read raises warnings, check the ordinary read before adding another override. For example, `na = character()` passes empty fields to numeric collectors and can create parse problems. The ordinary reader already recognizes empty fields while preserving a numeric code such as `99`.

The synthetic file below uses semicolons and decimal commas, which `read_csv2()` handles directly. Its default inference keeps the leading zeros in these IDs. Set `na = ""` to preserve the literal `"NA"` status and treat empty fields as missing. Convert day-first dates after import with `parse_date()` so extra text in the field triggers a parsing warning. Here `I(text_input)` tells readr that the string contains literal CSV data. When importing a file, give `read_csv2()` the path directly.

```r
library(dplyr)
library(readr)

text_input <- "record_id;visit_date;reading;status
0007;31/01/2024;1,5;NA
0042;01/02/2024;;active
0100;02/02/2024;0;active"

raw_visits <- read_csv2(I(text_input), na = "")

imported <- raw_visits |>
  mutate(visit_date = parse_date(visit_date, format = "%d/%m/%Y"))

imported
```

Here `"NA"` is a valid status string, the blank reading is missing, and zero is observed. IDs stay `0007, 0042, 0100`; readings are `1.5, NA, 0`. This policy is specific to this fixture. Encoding, grouping marks and date formats also require an explicit choice when ambiguous. `parse_number()` deliberately ignores surrounding text; do not use it to repair identifiers or conceal invalid measurements.

Use `trim_ws = FALSE` when the source or dictionary establishes that surrounding whitespace carries meaning. Inspect parsing issues on the object produced by the relevant step. Here `problems(raw_visits)` covers the initial read and `problems(imported$visit_date)` covers the subsequent date conversion. For a required rejection policy, apply `stop_for_problems()` to each relevant result or parse dates at import with `col_date()` and check the imported table.

## Excel, Names and Dates

Specify the intended sheet/range and column positions/types in `read_excel()`. Its `col_types` vector is positional, unlike named readr collectors. Use `"text"` for identifier columns and `"list"` only when inspecting genuinely mixed cell types. Examine warnings and source cells before accepting coercion.

A numeric cell displayed as `0007` may store only `7`. Reading it as text cannot recover the original formatting or a long identifier already rounded by Excel. Apply `stringr::str_pad(..., width = 4, pad = "0")` only when the dictionary establishes a four-character identifier and the stored value is recoverable. Otherwise retain the observed value and report the limitation.

Inspect duplicate/empty names before accepting automatic name repair. If names change, retain an original-to-derived mapping; do not silently normalize names referenced by a dictionary or join specification.

Use `col_date(format = ...)` or a deliberate parser such as `lubridate::dmy()` for known day/month order. Retain the original text when diagnosing malformed dates. Distinguish a date from an instant: set the intended timezone for timestamps and do not reinterpret spreadsheet serial dates without establishing their date system. Filling blank spreadsheet identifiers can restore a documented layout; filling an outcome across visits is a missing-data decision.

## Export Meaning

- Keep originals unchanged. Use the requested derived destination, not a hardcoded personal path.
- Use `saveRDS()` / `readRDS()` for an R handoff requiring ordinary classes, labels, factor levels and missing metadata. This does not guarantee compatibility with every external-pointer or custom class.
- Use `readr::write_csv()` for interchange when appropriate. Supply a dictionary describing types, units, label maps, level order and missing tokens when those matter; state the read specification for character identifiers.
- Use a format-specific writer only for a requested format. Verify supported attributes and any timezone handling. CSV, Excel and statistical formats do not preserve every R attribute.
- Compare a small read-back with the intended IDs, counts, dates, category levels and missingness. A successful write establishes neither metadata preservation nor correct interpretation by another program.

Checked APIs: readr 2.2.0, readxl 1.5.0.1, stringr 1.6.0 and lubridate 1.9.5. The online readxl site described 1.6.0 during review; local evidence is for 1.5.0.1. See [validation](https://github.com/brianmsm/r-workflow-plugins/blob/r-data-wrangling-v0.1.0/plugins/r-data-wrangling/docs/validation.md) for executed cases and limitations.

Sources: [readr readers](https://readr.tidyverse.org/reference/read_delim.html), [readxl cell/column types](https://readxl.tidyverse.org/articles/cell-and-column-types.html), [R4DS import](https://r4ds.hadley.nz/data-import.html), [R serialization](https://stat.ethz.ch/R-manual/R-devel/library/base/html/readRDS.html).
