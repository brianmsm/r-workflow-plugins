# Compare estimates with the same reference

This standalone synthetic example uses unstandardized differences in score points relative to a common control. The supplied limits are 95% confidence intervals. The extra decimals illustrate why the [formatter](https://davidgohel.github.io/flextable/reference/colformat_double.html) should leave the analysis values intact.

```r
library(flextable)

effects <- tibble::tibble(
  program = c("Workshop", "Practice"),
  estimate = c(1.204, -0.503),
  lower = c(0.302, -1.601),
  upper = c(2.396, 0.398)
)

effect_table <- flextable(effects) |>
  set_header_labels(
    program = "Program",
    estimate = "Difference",
    lower = "Lower",
    upper = "Upper"
  ) |>
  colformat_double(j = c("estimate", "lower", "upper"), digits = 2) |>
  add_footer_lines(
    "Program minus control in points. Limits give the 95% CI."
  ) |>
  autofit()

effect_table
```

For requested standalone Word delivery, run after the block above in the intended output directory.

```r
save_as_docx(effect_table, path = "effects.docx")
```

Check negative signs and limits near zero after formatting. Increase precision if rounding conceals a material difference. If reporting p-values, give small values as a bound at the reporting threshold instead of printing zero. If models use different samples, put each sample size next to its model and explain exclusions.
