# Colour that survives the delivery medium

Choose the role before the palette. Keep names and meanings stable across subsets, figures and slides. Start with one neutral series and one accent for a focal comparison. Use more colours only when they help identify categories.

| Role | R starting point | Check |
| --- | --- | --- |
| Unordered groups | A named manual scale or a small subset of Okabe–Ito | Keep identities stable after sorting. Pair hues with shape, line type, position or direct labels. Light yellow can disappear on white. |
| Low to high | `scale_fill_viridis_c()` or sequential HCL | Lightness should progress in one direction. Use discrete steps only for substantive bands. |
| Opposite departures | `scale_fill_gradient2(midpoint = 0)` for signed differences | Use a defensible centre and comparable extremes. Use a log ratio centred at zero for reciprocal ratios. |
| Missing, suppressed and structural cells | Distinct symbols or labels with a key | Never reuse the colour for a measured zero. Protect suppressed values in tooltips, alt text and exported data too. |

Use `colour` scales for lines and point outlines and `fill` scales for interiors. Avoid rainbow scales for ordered values. Do not rely on red versus green alone. A palette name cannot guarantee adequate contrast at the actual stroke width, opacity and background.

## Named categories with two independent cues

These synthetic percentages are independent group summaries at each wave, with 100 valid responses per group per wave. The lines show group trends. They do not track individuals.

```r
library(ggplot2)

rates <- tibble::tibble(
  wave = rep(1:3, 2),
  mode = rep(c("In person", "Online"), each = 3),
  percent = c(62, 65, 68, 51, 60, 67)
)

inks <- c("In person" = "#00619B", "Online" = "#A54400")

trend <- ggplot(rates, aes(wave, percent, colour = mode, linetype = mode)) +
  geom_line(linewidth = 1) +
  geom_point(aes(shape = mode), size = 1.8) +
  geom_text(
    aes(
      label = paste0(percent, "%"),
      vjust = ifelse(mode == "Online", 1.8, -0.8)
    ),
    show.legend = FALSE
  ) +
  scale_colour_manual(values = inks) +
  scale_linetype_manual(
    values = c("In person" = "solid", "Online" = "dashed")
  ) +
  scale_x_continuous(breaks = 1:3) +
  scale_y_continuous(labels = scales::label_percent(scale = 1)) +
  coord_cartesian(ylim = c(40, 80)) +
  labs(
    title = "The gap narrowed from 11 to 1 percentage point",
    x = "Survey wave",
    y = "Positive responses",
    colour = NULL,
    linetype = NULL,
    shape = NULL,
    caption = "Illustration · Independent samples, 100 valid responses per group per wave.",
    alt = "In person rose from 62% to 68%. Online rose from 51% to 67%."
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom")

trend
```

The visible 40–80% window separates close endpoints on this line plot. Recheck the range against every new value and interval before reuse. Update the evidence-based title and alternative text after changing inputs. These are descriptive differences in percentage points. Neither convergence nor a causal mechanism has been tested.

## Optional colour verification

For the example above, check marks against the actual background and inspect the whole figure under simulated deficiencies and in grayscale. Use the same mapping for shapes or line patterns if two colours become similar.

```r
colorspace::contrast_ratio(inks, "white")
colorspace::swatchplot(
  inks,
  colorspace::deutan(inks),
  colorspace::desaturate(inks)
)
```

For web delivery, check [WCAG non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) for essential graphical objects against adjacent colours where required (3:1). Text has its own criteria. A background check alone cannot certify touching marks or a whole figure. See [Zeileis et al. on colorspace](https://www.jstatsoft.org/article/view/v096i01), [ggplot2 colour scales](https://ggplot2-book.org/scales-colour.html) and [Wilke on colour roles](https://clauswilke.com/dataviz/color-basics.html).
