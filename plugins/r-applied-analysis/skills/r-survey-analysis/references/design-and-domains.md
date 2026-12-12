# Survey designs, domains and replicate variance

Read before analyzing a probability sample or changing an existing design. The examples use new synthetic records and a with-replacement first-stage variance approximation; their weights do not document any real survey.

## Design information changes inference

| Component | Establish before analysis |
| --- | --- |
| Weight | Final sampling/nonresponse/calibration meaning, unit and population scale. Frequency and precision weights are different. |
| PSU/cluster | Actual first and subsequent sampling stages. Reused IDs across strata need correct nesting; unique person IDs cannot replace PSUs. |
| Stratum | Sampling strata, not every substantive subgroup. A domain is a population subset, not necessarily a design stratum. |
| FPC | Known population size or sampling fraction for the relevant stage. A sample group size is not an FPC. Omission implies a with-replacement approximation at the top stage for the ordinary design. |
| Replicates | Provider's BRR/Fay/jackknife/bootstrap type, combined weights, scale, rscales, Fay coefficient and centering (mse). Column names alone do not identify these. |
| Missing design variables | Resolve from documentation/source provenance. Do not invent weights, clusters or strata, or silently drop records with missing design information. |

Inspect PSUs per stratum and the design's actual df, not just the record count. A singleton PSU may be a documented certainty unit or a variance-estimation problem. Preserve the project/provider policy: `survey.lonely.psu`, domain adjustments and replicate construction have different implications. Do not choose "adjust", "average" or "certainty" merely to remove an error; document any justified policy and its sensitivity.

## A synthetic Taylor design

Here PSU IDs repeat across strata; `nest = TRUE` relabels them. It does not correct genuinely wrong IDs. The data have four sampled PSUs per stratum and four records per PSU. There is no asserted FPC.

To reproduce the example, create `survey_data` with the [synthetic input setup](example-data.md). For an actual survey, identify the equivalent design columns from its sampling documentation before declaring the design.

```r
library(dplyr)
library(survey)

survey_design <- svydesign(
  ids = ~psu,
  strata = ~stratum,
  weights = ~weight,
  data = survey_data,
  nest = TRUE
)
summary(survey_design)
```

For actual multistage designs, use the documented stage-specific IDs/FPCs and PPS rules. This example uses a single stage and supplied weights.

## Domains preserve the parent design

Build the design on the full sampled records covered by the sampling documentation, then subset the design. Here `domain` identifies eligible respondents, `event` is a recorded 0/1 outcome for each respondent, and `score_observed` contains recorded scores with some missing responses. PSUs with no domain members contribute zeros to the parent design's domain variance calculation. Rebuilding from filtered rows can discard that information.

```r
domain_design <- subset(survey_design, domain) |>
  update(eligible = 1L, observed_score = as.integer(!is.na(score_observed)))

model.frame(domain_design) |>
  summarise(
    n_eligible = n(),
    n_observed = sum(observed_score),
    n_missing = n_eligible - n_observed
  )

svytotal(~ eligible + event + observed_score, domain_design)
```

The constant-one total estimates the eligible domain population only when weights are on that population scale. The event and observed-score indicators estimate the corresponding weighted totals. With normalized weights, report the scale of these totals.

### A mean and a proportion

The score mean targets observed outcomes among eligible respondents. Subsetting to observed scores also makes the degrees of freedom reflect the PSUs and strata supporting that outcome. Missing outcomes can change the target and do not become observed by weighting.

```r
domain_observed_design <- subset(domain_design, observed_score == 1)
domain_observed_mean <- svymean(~score_observed, domain_observed_design)
domain_observed_mean
confint(domain_observed_mean, df = degf(domain_observed_design))

svyciprop(~event, domain_design)
```

The score interval uses a t reference with the observed-outcome design df. The default `confint(svystat)` uses a normal approximation. `svyciprop()` displays the weighted event proportion and bounded interval using its default logit method, 95% confidence and the event domain's design df. For an event with missing records, define its observed-outcome denominator in the design as done for scores. For boundary proportions of zero or one, check which interval procedures are supported and appropriate before choosing one.

### Optional diagnostic when the contributing PSUs change

To locate a loss of support, start with the full sample so even strata with no observed outcomes remain visible. Here `domain` is a complete logical indicator. These are counts of distinct first-stage units within each stratum.

```r
survey_data |>
  mutate(observed = domain & !is.na(score_observed)) |>
  summarise(
    sampled_psus = n_distinct(psu),
    eligible_psus = n_distinct(psu[domain]),
    observed_psus = n_distinct(psu[observed]),
    .by = stratum
  )
```

Compare `degf(survey_design)`, `degf(domain_design)` and `degf(domain_observed_design)` on the designs themselves. Losing respondents may leave every contributing PSU intact, as it does here for the missing scores. If a stratum has just one contributor, check `getOption("survey.lonely.psu")` and `getOption("survey.adjust.domain.lonely")` against the design documentation. Keep the affected counts and variance decision with the estimate when they change its interpretation.

### Means by stratum

This example uses the full survey design to describe observed scores in each stratum.

```r
svyby(~score_observed, ~stratum, survey_design, svymean, na.rm = TRUE)
```

`svyby()` displays standard errors by default. Choose degrees of freedom and an interval procedure separately when reporting intervals. When extracting results during inspection, note that `SE()` can return a matrix. Match terms in coefficient order before combining estimates or uncertainty from different objects.

If the project already uses `srvyr`, verify the chosen summary against the native `survey` calculation for the same design, domain and uncertainty procedure.

## A bounded replicate example

For a known ordinary stratified Taylor design, JKn conversion illustrates how to estimate the same observed-score mean with replicate variance. Construct replicates from the full design before subsetting. Provider-supplied replicate weights should be declared with `svrepdesign()` and their documented metadata.

```r
# Build the replicate weights from the full sample before subsetting.
domain_replicates <- survey_design |>
  as.svrepdesign(type = "JKn", mse = TRUE) |>
  subset(domain & !is.na(score_observed))
domain_replicate_mean <- svymean(~score_observed, domain_replicates)
domain_replicate_mean
confint(domain_replicate_mean, df = degf(domain_replicates))
```

Replicate df depend on the replicate design/rank. A ratio mean's finite-replicate variance can differ from Taylor linearization. Here `mse = TRUE` centers replicate deviations on the full-sample estimate.

## Sources and checks

Primary [survey manual](https://cran.r-project.org/web/packages/survey/refman/survey.html): sections `svydesign`, `subset.survey.design`, `surveyoptions`, `svyciprop`, `svyby`, `as.svrepdesign` and `svrepdesign`. Lumley's [Complex Surveys companion](https://r-survey.r-forge.r-project.org/survey/) provides the book/software context; use the CRAN manual or installed help if that site is unavailable.

The [validation runner](../../../tests/numerical-validation.R) checks the mean against an explicit weighted ratio, Taylor variance against PSU influence totals including zero-domain PSUs, and JKn variance against the replicate-weight formula. See the [validation record](../../../docs/validation.md) for the scope of the reviewed cases.
