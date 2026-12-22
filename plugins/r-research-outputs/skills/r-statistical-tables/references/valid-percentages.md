# Valid responses by group

Each synthetic row is one eligible person answering once. TRUE means yes, FALSE means no and NA means missing. Following the [SAMPL guidance](https://www.equator-network.org/wp-content/uploads/2013/07/SAMPL-Guidelines-6-27-13.pdf), keep the numerator and denominator visible. Run with dplyr and flextable.

```r
library(dplyr)
library(flextable)

responses <- tibble(
  group = c("A", "A", "A", "A", "B", "B", "C"),
  answer = c(TRUE, TRUE, FALSE, NA, FALSE, NA, NA)
)

rates <- responses |>
  summarise(
    yes = sum(answer, na.rm = TRUE),
    valid = sum(!is.na(answer)),
    missing = sum(is.na(answer)),
    .by = group
  ) |>
  mutate(percent = if_else(valid > 0, 100 * yes / valid, NA_real_))

rates

flextable(rates) |>
  set_header_labels(
    group = "Group",
    yes = "Yes",
    valid = "Valid",
    missing = "Missing",
    percent = "Yes (%)"
  ) |>
  colformat_double(j = "percent", digits = 1, na_str = "—") |>
  add_footer_lines(
    "Percent of valid responses. A dash indicates no valid responses."
  ) |>
  autofit()
```

Group A has two yes responses among three valid answers. Compare B's observed zero with C's undefined percentage. A group absent from the source has no row here. Use the sampling frame to identify required groups before displaying empty cells. For survey data, use the supplied design estimates and their uncertainty alongside appropriately labeled counts.

## One cell, two denominators

Of 60 pass holders, 15 used a locker. There were 20 locker users in total. The columns “Locker use among pass holders” (15/60, 25%) and “Pass holders among locker users” (15/20, 75%) use the same numerator. Show each base alongside its percentage.

## Model-derived group totals

State whether the supplied totals count assigned cases or sum membership probabilities. Label survey weighting separately and keep observed counts distinct from estimated totals.

## When the project uses gt for HTML

Reuse `rates` above. Its percentages already range from 0 to 100. Disable the default multiplication in [fmt_percent()](https://gt.rstudio.com/reference/fmt_percent.html) to avoid inflating them a second time. For proportions on a 0 to 1 scale keep the default.

```r
library(gt)

rates |>
  gt() |>
  cols_label(
    group = "Group",
    yes = "Yes",
    valid = "Valid",
    missing = "Missing",
    percent = "Yes (%)"
  ) |>
  fmt_percent(columns = percent, decimals = 1, scale_values = FALSE) |>
  sub_missing(columns = percent, missing_text = "—") |>
  tab_source_note(
    "Percent of valid responses. A dash indicates no valid responses."
  )
```
