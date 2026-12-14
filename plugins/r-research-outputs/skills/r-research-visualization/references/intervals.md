# Contrasts with supplied confidence limits

These synthetic differences compare each program with the same control in score points. The analysis supplied asymmetric 95% confidence limits. Use the original contrast labels and method in a real figure. Run independently with ggplot2.

```r
library(ggplot2)

effects <- tibble::tibble(
  program = c("Workshop", "Practice"),
  estimate = c(1.204, -0.503),
  lower = c(0.302, -1.601),
  upper = c(2.396, 0.398)
)

ggplot(effects, aes(estimate, program)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = lower, xmax = upper)) +
  labs(x = "Program minus control (points, 95% CI)", y = NULL) +
  theme_minimal()
```

Check the [interval mapping](https://ggplot2.tidyverse.org/reference/geom_linerange.html) against both endpoints, including values across the null. For positive ratios on their original scale use a reference of one and consider a log axis. Avoid exponentiating ratios twice. Identify whether limits describe a mean, prediction or another target. To compare programs directly obtain the corresponding contrast and uncertainty from the analysis. Interval overlap alone cannot supply that test.
