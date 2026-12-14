---
name: r-meta-analysis
description: "Use for quantitative synthesis of study effects in R with metafor, including sampling variances, random effects, prediction intervals, moderators and nested effect estimates. Excludes individual-level regression and literature retrieval."
---

# Meta-analysis

Before pooling, specify the population, outcome, contrast, follow-up, effect direction and population of studies. Map reports to independent samples. Resolve overlapping participants, multiple outcomes and shared comparators before counting studies. If the effects answer different questions, present separate summaries or explain why pooling is unwarranted.

For reported intervals, correlations, ratios or a forest plot, consult [conversion and display methods](references/conversions-and-displays.md). For [group summaries](references/effects.md), check for shared controls. A [nested random effect](references/effects.md#when-true-effects-are-nested) models heterogeneity. Shared controls also require sampling covariance in `V`. For independent studies with compatible estimates `yi` and **sampling variances** `vi`, adapt the following public [writing intervention example](https://wviechtb.github.io/metadat/reference/dat.bangertdrowns2004.html). Keep the supplied effect scale.

```r
library(metafor)

writing <- dat.bangertdrowns2004
average <- rma(yi, vi, data = writing, test = "knha")
average
predict(average)
```

Here the target is the mean of varying true effects. REML estimates between-study variance and Knapp–Hartung adjusts inference for the mean. Justify the target before seeing the heterogeneity test. Distinguish the mean's confidence interval from a prediction interval for a true effect in a comparable setting. Few studies can leave both heterogeneity and prediction highly uncertain. Report study count, effect metric, uncertainty, tau-squared and practical dispersion. I-squared depends on study precision.

For a forest plot, align each estimate and interval with its study and mark dependent rows from the same sample. Label the pooled mean and any prediction interval separately. Explain whether plausible effects in comparable settings include materially different outcomes even when the mean is precise.

For a proposed moderator, check its support across independent studies and refit with a prespecified `mods` formula. Compare on the same eligible rows. Plot fitted means and their uncertainty only over supported study profiles, showing where the studies lie. A study-level slope cannot establish an individual interaction. Check influence with `leave1out(average)` for the intercept-only example when relevant. Retain the primary analysis alongside justified sensitivity estimates. Funnel asymmetry has multiple causes and a symmetric plot cannot rule out selective reporting.

Consult [Cochrane chapter 10](https://training.cochrane.org/handbook/current/chapter-10), [Viechtbauer (2010)](https://www.jstatsoft.org/article/view/v036i03) and the [current rma documentation](https://wviechtb.github.io/metafor/reference/rma.uni.html).
