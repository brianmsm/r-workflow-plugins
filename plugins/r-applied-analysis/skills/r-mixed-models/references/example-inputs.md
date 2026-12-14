# Synthetic inputs for the mixed-model examples

Use the corresponding block to reproduce a worked example in a fresh session. The Gaussian data have one score per person and week. The binary data have one response per person and trial. Both hold the observation schedule constant across people and simulate a person-specific baseline.

## Gaussian scores

```r
library(dplyr)

set.seed(412)
scores <- expand.grid(week = 0:4, person = factor(seq_len(36)))
person_baseline <- rnorm(nlevels(scores$person), sd = 2)
scores <- scores |>
  mutate(
    score = 10 +
      0.6 * week +
      person_baseline[as.integer(person)] +
      rnorm(n(), sd = 1.2)
  )
```

## Binary responses

Each person has six trials in each cue condition. The cue alternates in this fixture and the simulation assumes no effect of trial order.

```r
library(dplyr)

set.seed(631)
trials <- expand.grid(trial = seq_len(12), person = factor(seq_len(80)))
trials <- trials |>
  mutate(cue = (trial - 1L) %% 2L)
person_baseline <- rnorm(nlevels(trials$person), sd = 1.4)
log_odds <- -2 + 0.8 * trials$cue + person_baseline[as.integer(trials$person)]
trials <- trials |>
  mutate(success = rbinom(n(), size = 1, prob = plogis(log_odds)))
```
