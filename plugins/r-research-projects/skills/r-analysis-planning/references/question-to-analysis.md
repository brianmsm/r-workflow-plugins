# One study, two questions

A simulated cohort contains 120 volunteers. Each person has one row, baseline score, workshop attendance recorded before week six, and a week-six score or a missing value. Attendance is self-selected. The score units are the same at baseline and week six.

| Question | Target and scope | Analysis and interpretation |
| --- | --- | --- |
| What did volunteers with observed week-six scores score on average? | Mean week-six score among responders in this cohort. | Report the observed arithmetic mean and count against the eligible total. A cohort summary needs no sampling interval for this finite set of observed scores. |
| How did week-six scores differ by workshop attendance at the same baseline score? | Conditional mean difference in score points, attended minus did not attend, among responders. | Fit a linear model with baseline and attendance, assuming a common baseline slope. Report the attendance coefficient and its interval with the model's sample size. Interpret it as an adjusted association within the range of baseline overlap. |

A prediction from baseline would define which information is available at prediction time, which future cohort the model must serve and how held-out performance will be measured. A causal question would need its own target and design justification, including comparability between attendance strategies and assumptions about selection into follow-up.

## Reproduce the synthetic example

This setup uses base R and tibble. Missing follow-up is deliberately more frequent among workshop attendees to expose the distinction between the cohort and the observed sample.

```r
set.seed(412)
baseline <- rnorm(120, mean = 50, sd = 8)
attended <- rbinom(120, size = 1, prob = plogis((baseline - 50) / 10))
score_week6 <- 20 + 0.6 * baseline + 3 * attended + rnorm(120, sd = 4)
score_week6[sample(which(attended == 1), 12)] <- NA
score_week6[sample(which(attended == 0), 3)] <- NA
cohort <- tibble::tibble(baseline, attended, score_week6)
```

### Describe observed scores

```r
responders <- subset(cohort, !is.na(score_week6))
c(eligible = nrow(cohort), observed = nrow(responders))
mean(responders$score_week6)
```

### Estimate the adjusted association

Here baseline and attendance are complete. In another study, define the model sample from the selected missing-data approach and account for missing predictors as well as missing outcomes.

```r
attendance_fit <- lm(score_week6 ~ attended + baseline, data = responders)
summary(attendance_fit)
confint(attendance_fit, "attended")
nobs(attendance_fit)
```

### Preserve the evidence that informs interpretation

```r
with(cohort, table(attended, week6_observed = !is.na(score_week6)))
with(responders, tapply(baseline, attended, range))
```

Keep the follow-up counts with the sample description. Unequal follow-up makes extrapolation to all volunteers a separate methodological decision. Group ranges screen for lack of overlap. Inspect the distribution within that overlap and the fit's residuals when judging the common linear slope and standard errors. Ignore unsupported baseline regions when interpreting the contrast. For a full-cohort target, specify an approach for missing outcomes with assumptions and a sensitivity analysis tied to plausible differences between respondents and nonrespondents.

### Sources

- Hernán, Hsu and Healy distinguish descriptive, predictive and causal purposes. [Classification of data science tasks](https://arxiv.org/abs/1804.10846).
- Hernán and Robins specify the protocol components and design constraints of a causal comparison. [Target trial emulation](https://pmc.ncbi.nlm.nih.gov/articles/PMC4832051/).
- Nosek and colleagues discuss the role of timing and disclosure in planned and exploratory research. [The preregistration revolution](https://doi.org/10.1073/pnas.1708274114).
