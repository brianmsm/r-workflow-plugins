# Panels, accessibility and final delivery

## Pick the smallest tool set

| Need | Starting point | Boundary |
| --- | --- | --- |
| An editable statistical figure | ggplot2 with native scales, labels, facets and themes | Use a supported model plot directly if it already answers the question. |
| Palette design or perceptual verification | colorspace for HCL palettes, simulations and contrast | Keep verification outside the analysis unless colour assessment is requested. |
| Several distinct plots sharing a reading sequence | patchwork for layout and guide placement | Prefer facets for the same measure across subgroups. Avoid a dependency just to decorate a single plot. |

For facets, compare magnitudes on common scales. Label free scales explicitly and use them only when the question concerns within-panel structure. Check each layer's grouping key. A layer missing the facet variable can repeat a pooled estimate in every panel. With patchwork, collect legends only when the semantics, breaks and scales agree. Align time, category ordering and plot regions. Refer to panels in reading order. See [facets](https://ggplot2.tidyverse.org/reference/facet_wrap.html) and [layouts](https://patchwork.data-imaginist.com/articles/guides/layout.html).

## When a second panel earns its space

The same regional comparison can support two decisions. Who has the larger unmet share? Where are more places needed? These are complete synthetic counts for one period. The rates have different bases. Use either panel alone if the reader needs just one answer.

```r
library(ggplot2)
library(patchwork)

requests <- tibble::tibble(
  region = c("North", "South", "West"),
  eligible = c(100, 400, 200),
  waiting = c(40, 80, 60)
) |>
  dplyr::mutate(region = reorder(region, waiting / eligible))

share <- ggplot(requests, aes(waiting / eligible, region)) +
  geom_col(fill = "#00619B", width = 0.6) +
  scale_x_continuous(labels = scales::label_percent()) +
  labs(title = "Share of eligible people waiting", x = NULL, y = NULL) +
  theme_minimal(base_size = 12)

volume <- ggplot(requests, aes(waiting, region)) +
  geom_col(fill = "#525E69", width = 0.6) +
  labs(title = "People waiting", x = NULL, y = NULL) +
  theme_minimal(base_size = 12)

comparison <- (share | volume) +
  plot_annotation(
    title = "North has the highest rate, South the largest queue",
    caption = "Illustration · Eligible people: North 100, West 200, South 400."
  )

comparison
```

For a narrow screen, stack panels with `share / volume` and shorten or wrap the heading. State in the host's accessible description that North has 40 of 100 waiting, West 60 of 200 and South 80 of 400. A screen reader should not have to infer which two bars correspond.

## Deliver the rendering the reader will see

- **Article or print.** Use the actual column width, required fonts and accepted file type. Use vector output for line work when supported. For raster output set physical dimensions and resolution together. Verify thin lines, symbols and grayscale in the final embedding.
- **Talk or lesson.** Check from viewing distance. Enlarge the comparison and reduce simultaneous labels before shrinking text. Reveal related views in a stable frame when explaining the encoding. Keep a complete static version.
- **Web or dashboard.** Check a narrow viewport and zoom. Make essential values available without hover or colour alone. Verify filters, denominators, focus order and empty states. Provide an accessible table or longer description for complex relationships.
- **Accessible alternative.** A caption supplies visible context and sources. Alt text conveys the figure's purpose and key evidence in context. Set it in the final host, such as Quarto's `fig-alt`, and inspect the rendered result. A ggplot label alone does not assure that a Word document or web page carries the description. Avoid word-for-word repetition. See [W3C complex images](https://www.w3.org/WAI/tutorials/images/complex/) and [R for Data Science](https://r4ds.hadley.nz/communication.html).

For a requested file use [ggsave](https://ggplot2.tidyverse.org/reference/ggsave.html) with the explicit plot, dimensions and units. For instance, after the example above:

```r
ggsave("queues.pdf", plot = comparison, width = 8, height = 4, units = "in")
```

For a raster submission change the extension to `.png` or `.tiff` and supply the required `dpi` at final size. Choose `.svg` or `.pdf` for supported vector workflows. Confirm device support, font handling and any rasterized layers. Export a base plot by opening the intended graphics device, drawing it and closing that device.

Open the export. Check the first comparison a reader sees, overlaps, clipping, axis units, reference values and whether an opposing observation or crucial caveat disappeared. Verify marks against the unrounded source. For a layer-level test, use the public [ggplot2 layer helpers](https://ggplot2.tidyverse.org/reference/ggplot_build.html). Pass a layer number only when its role is known. A successful export alone cannot establish readability.
