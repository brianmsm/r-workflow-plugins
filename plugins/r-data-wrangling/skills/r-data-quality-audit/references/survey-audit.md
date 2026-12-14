# Audit synthetic survey submissions

Run the blocks in order in R with dplyr and tidyr. Each row represents an exported submission, with one expected per participant and wave. The synthetic dictionary declares character participant IDs, integer waves 1 and 2, and a logical page indicator with known values. The page contains four items shown in order with common options 1–5. On a shown page, `99` means an explicit no-answer and `NA` means blank. All cells on an unshown page should be blank. The example uses an in-memory row number to locate a record in this snapshot.

```r
library(dplyr)
library(tidyr)

responses <- tribble(
  ~participant  , ~wave , ~shown , ~q1 , ~q2 , ~q3 , ~q4 ,
  "A01"         , 1L    , TRUE   ,   1 ,   2 ,   3 ,   4 ,
  "A01"         , 2L    , TRUE   ,   2 ,   3 ,   4 ,   5 ,
  "A01"         , 1L    , TRUE   ,   1 ,   2 ,   3 ,   4 ,
  "A02"         , 1L    , TRUE   ,   4 ,   4 ,   4 ,   4 ,
  "A02"         , 1L    , TRUE   ,   4 ,   8 ,   4 ,  99 ,
  "A03"         , 3L    , TRUE   , NA  , NA  , NA  , NA  ,
  NA_character_ , 1L    , TRUE   ,   1 ,   2 ,   3 ,   4 ,
  "A04"         , 1L    , FALSE  , NA  , NA  , NA  , NA  ,
  "A05"         , 1L    , TRUE   ,   2 ,   2 , NA  ,   2 ,
  "A06"         , 1L    , FALSE  ,   3 , NA  , NA  , NA
)
items <- c("q1", "q2", "q3", "q4")
valid_codes <- 1:5
```

## Submission and key findings

Inspect incomplete keys, out-of-range waves, exact repeats, and repeated keys in the declared schedule. The version count compares substantive fields within each key. A01 has an exact repeat at wave 1 and a legitimate wave 2 submission. A02 has conflicting values at wave 1. A03 has a wave outside the dictionary. Use the locators in `repeated_keys$source_rows` to trace the submissions for each repeated key. Repeat status alone gives no basis for selecting a submission. [R documentation for `duplicated()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/duplicated.html), [dplyr documentation for `pick()`](https://dplyr.tidyverse.org/reference/pick.html)

```r
submissions <- responses |>
  mutate(
    source_row = row_number(),
    missing_participant = is.na(participant) | trimws(participant) == "",
    incomplete_key = missing_participant | is.na(wave),
    unexpected_wave = !is.na(wave) & !(wave %in% 1:2)
  )

submission_counts <- submissions |>
  summarise(
    records = n(),
    known_participants = n_distinct(participant[!missing_participant]),
    valid_keys = n_distinct(
      participant[!incomplete_key & !unexpected_wave],
      wave[!incomplete_key & !unexpected_wave]
    )
  )

missing_keys <- submissions |>
  filter(incomplete_key)
unexpected_waves <- submissions |>
  filter(unexpected_wave)
exact_repeats <- submissions |>
  filter(duplicated(responses) | duplicated(responses, fromLast = TRUE))
repeated_keys <- submissions |>
  filter(!incomplete_key, !unexpected_wave) |>
  summarise(
    records = n(),
    versions = nrow(distinct(pick(shown, all_of(items)))),
    source_rows = list(source_row),
    .by = c(participant, wave)
  ) |>
  filter(records > 1)

submission_counts
missing_keys
unexpected_waves
exact_repeats
repeated_keys
```

## Item findings and denominators

This example has a known page indicator. If applicability is unknown in an audit, record it as unknown and disclose the resulting denominator limit. Keep blank cells when pivoting to item-level evidence. Here the eligible denominator counts every shown-page cell, including invalid codes, and the two kinds of unanswered cells are tallied separately. Report that denominator as exported opportunities while the repeated keys are unresolved. [tidyr documentation for `pivot_longer()`](https://tidyr.tidyverse.org/reference/pivot_longer.html)

```r
item_audit <- submissions |>
  select(source_row, participant, wave, shown, all_of(items)) |>
  pivot_longer(all_of(items), names_to = "item", values_to = "code") |>
  mutate(
    status = case_when(
      !shown & !is.na(code) ~ "unexpected_on_skip",
      !shown ~ "expected_skip",
      is.na(code) ~ "blank",
      code == 99 ~ "no_answer",
      code %in% valid_codes ~ "valid",
      .default = "unexpected_code"
    )
  )

item_findings <- item_audit |>
  filter(status %in% c("unexpected_code", "unexpected_on_skip"))
item_findings

item_summary <- item_audit |>
  summarise(
    eligible = sum(shown),
    blank = sum(status == "blank"),
    no_answer = sum(status == "no_answer"),
    unexpected_code = sum(status == "unexpected_code"),
    .by = item
  )
item_summary
```

## Review a response pattern

Measure the longest run of a valid raw option on the shown page. In this example gaps and unusable codes break a run. Keep them in their original positions in the diagnostic matrix. No usable responses gives an undefined run. Keep the explicit run calculation unless a helper preserves the breaks and returns an undefined result for an empty row. Interpret the run alongside the number of usable responses. A run of four on a four-item page can be genuine and this example sets no exclusion threshold. [Meade and Craig](https://doi.org/10.1037/a0028085), [R documentation for `rle()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/rle.html)

```r
pattern_items <- submissions |>
  mutate(across(
    all_of(items),
    ~ replace(.x, !shown | !(.x %in% valid_codes), NA)
  )) |>
  select(all_of(items))

longest_run <- apply(pattern_items, 1, function(x) {
  runs <- rle(x)
  valid_lengths <- runs$lengths[!is.na(runs$values)]
  if (length(valid_lengths) == 0L) NA_integer_ else max(valid_lengths)
})

pattern_review <- submissions |>
  transmute(
    source_row,
    participant,
    wave,
    eligible_items = if_else(shown, length(items), 0L),
    usable_items = rowSums(!is.na(pattern_items)),
    longest_run
  )
pattern_review
```

Keep the submission, item and pattern findings for review. In this example all 10 submissions remain available. Record a disposition for each consequential finding once its evidence and proposed treatment have been reviewed.
