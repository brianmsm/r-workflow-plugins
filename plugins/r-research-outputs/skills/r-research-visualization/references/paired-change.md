# Two visits with incomplete pairs

A mean at each visit hides which people changed and whether both means describe the same people. See [Weissgerber et al. on paired displays](https://doi.org/10.1371/journal.pbio.1002128).

Here each synthetic row is an observed visit. The absent second visit must contribute neither a zero nor a line. Run from a fresh session with dplyr and ggplot2.

```r
library(dplyr)
library(ggplot2)

visits <- tibble::tribble(
  ~id , ~visit   , ~score ,
    1 , "Before" ,      6 ,
    1 , "After"  ,      9 ,
    2 , "Before" ,      8 ,
    2 , "After"  ,      7 ,
    3 , "Before" ,      5
)

visits |>
  count(id, visit)

visits <- visits |>
  mutate(visit = factor(visit, levels = c("Before", "After")))

pairs <- visits |>
  filter(n() == 2, .by = id)

ggplot(visits, aes(visit, score)) +
  geom_line(data = pairs, aes(group = id), colour = "grey45") +
  geom_point(size = 2) +
  labs(
    x = NULL,
    y = "Score (points)",
    caption = "Lines connect both visits of the same participant."
  ) +
  theme_minimal()
```

Check one record per person and visit and two allowed visit labels before using the row count to select pairs. With explicit missing scores, count those first and select observed scores before forming pairs. With more visits, retain gaps so a missing intermediate visit does not imply continuous observation. For a complete-pair analysis show the matching sample or clearly identify the extra observations.
