# What does the general factor represent?

Choose from the content theory and score use. These are separate continuous, complete-data ML examples with independent cases. Load lavaan and use the matching preparation link for each. Compare alternatives only on common observations and indicators. Start with a defensible correlated-domain baseline. Better global fit alone cannot justify a general score.

## Direct general and specific effects

In the [bifactor data](example-data.md#general-and-specific-factors), every item measures a common trait plus one residual domain. Here all latent covariances are fixed at zero and latent variances at one.

```r
bifactor <- '
  g =~ a1 + a2 + a3 + a4 + b1 + b2 + b3 + b4 +
       c1 + c2 + c3 + c4 + d1 + d2 + d3 + d4
  A =~ a1 + a2 + a3 + a4
  B =~ b1 + b2 + b3 + b4
  C =~ c1 + c2 + c3 + c4
  D =~ d1 + d2 + d3 + d4
'
fit_bi <- cfa(bifactor, data = bi_items, std.lv = TRUE, orthogonal = TRUE)
summary(fit_bi, standardized = TRUE, fit.measures = TRUE)
```

Check convergence, SEs, residual variances and local fit. Look for specifics defined by a single loading, unstable signs after factor alignment or a general factor dominated by one domain. Weak or collapsed specifics can invalidate the intended decomposition even with attractive fit. Withhold affected coefficients in that case.

For an admissible solution with these independent errors, inspect the standardized-item sum and its subscales using [Rodriguez et al.](https://pubmed.ncbi.nlm.nih.gov/26514921/).

```r
indices <- BifactorIndicesCalculator::bifactorIndices(fit_bi)
indices$ModelLevelIndices
indices$FactorLevelIndices
```

Total omega includes all common sources. Hierarchical omega isolates the general contribution to total score variance. For each domain, inspect hierarchical subscale omega for its unique contribution after accounting for the general factor. ECV concerns common variance, PUC the share of pairs without a shared specific factor. Neither establishes unidimensionality. Keep these point estimates distinct from raw or ordinal score reliability. For intervals, justify the resampling unit, refit and align factors, and disclose failed or inadmissible draws.

## Indirect general effects

In the [hierarchical data](example-data.md#four-hierarchical-domains), items measure domains and the higher factor explains domain covariance. With only three first-order factors the conventional one-factor upper level is just identified. Four permit testing restrictions on those covariances.

```r
hierarchy <- '
  A =~ a1 + a2 + a3 + a4
  B =~ b1 + b2 + b3 + b4
  C =~ c1 + c2 + c3 + c4
  D =~ d1 + d2 + d3 + d4
  g =~ A + B + C + D
'
fit_higher <- cfa(hierarchy, data = domain_items)
summary(fit_higher, standardized = TRUE, fit.measures = TRUE)
```

Inspect both loading levels and residual domain variances. With an admissible model, define the composite explicitly in semTools 0.5-10 for the raw sum using the model-implied variance denominator. The numerator uses the paths through the domains. Domain-specific residual variance remains in the denominator.

```r
total <- "score <~ a1 + a2 + a3 + a4 + b1 + b2 + b3 + b4 +
                   c1 + c2 + c3 + c4 + d1 + d2 + d3 + d4"
semTools::compRelSEM(fit_higher, W = total, obs.var = FALSE, simplify = -1)
```

## Reference domain (S-1)

On the same [domain items](example-data.md#four-hierarchical-domains), suppose A defines the construct by design. Its items load only on the reference factor. Other specifics represent residual domains given A and can correlate with each other. This changes the estimand. Never choose the reference merely to eliminate an improper solution. See [Eid et al.](https://doi.org/10.1037/met0000083).

```r
reference_model <- '
  ref =~ a1 + a2 + a3 + a4 + b1 + b2 + b3 + b4 +
         c1 + c2 + c3 + c4 + d1 + d2 + d3 + d4
  B =~ b1 + b2 + b3 + b4
  C =~ c1 + c2 + c3 + c4
  D =~ d1 + d2 + d3 + d4
  ref ~~ 0*B + 0*C + 0*D
'
fit_reference <- cfa(reference_model, data = domain_items, std.lv = TRUE)
summary(fit_reference, standardized = TRUE, fit.measures = TRUE)
```

Check how well A defines the reference, the remaining specific loadings and the residual domain correlations. Orthogonal bifactor index formulas cannot simply be carried across.

## Ordered bifactor

Reuse the [direct-effects syntax](#direct-general-and-specific-effects) with [four-category responses](example-data.md#ordered-bifactor-indicators). Check the response key, univariate counts and sparse bivariate tables first. All items are ordered here, so lavaan uses WLSMV. Inspect thresholds, standardized latent-response loadings, specific-factor stability and scaled fit.

```r
fit_ordered_bi <- cfa(
  bifactor,
  data = ordered_bi,
  ordered = TRUE,
  std.lv = TRUE,
  orthogonal = TRUE
)
summary(fit_ordered_bi, standardized = TRUE, fit.measures = TRUE)
```

With a defensible model and unit-spaced category sum, pass the fitted object so BifactorIndicesCalculator can use its thresholds for categorical omega. ECV still describes the common variance of latent responses. Feeding only the loading matrix loses the threshold information.

```r
ordered_indices <- BifactorIndicesCalculator::bifactorIndices(fit_ordered_bi)
ordered_indices$ModelLevelIndices
```
