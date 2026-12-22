---
name: r-power-analysis
description: "Justify sample size, interval precision, prospective power or detectable effects in R. Use for analytical calculations, Monte Carlo power for regression, multilevel or CFA/SEM models, or a SimSolve search for a target operating characteristic."
---

# R Power Analysis

## Define the Planning Target

- State the target parameter or contrast, its units, the sampling and assignment units, the analysis model, and the planned test or interval. Define the smallest relevant effect and substantiate plausible values for effects and nuisance parameters. Use sensitivity ranges when pilot or published estimates are uncertain.
- For power, specify the null and alternatives, alpha, sidedness, target power, and any multiplicity or joint decision rule. For precision, specify the interval method, confidence level, target width, and whether the criterion is a planned/expected width or a probability of meeting it. A fixed sample size can support a detectable-effect calculation or precision assessment. Use estimates and intervals to report an already observed result.
- Track per-arm, total, cluster and analyzable sizes explicitly. Apply allocation, retention and recruitment assumptions on the relevant unit and round up to a feasible design. Simulate informative loss when relevant; inflating enrollment addresses head counts alone.

## Match the Calculation to the Analysis

Match the target to [two independent means](references/planning-examples.md#two-independent-means), [precision for one mean](references/planning-examples.md#precision-for-one-mean) or [simulated latent association](references/planning-examples.md#monte-carlo-power-for-a-latent-association).

- Use a closed-form or numerical power calculation when its sampling assumptions match the planned analysis. Check the integer design by recomputing the target after rounding. For common designs, match the exact contrast or test, accounting for variance, allocation, repeated measures and covariate structure.
- Simulate when planned estimation, clustering, binary/rare events, repeated measures, missingness, thresholds, or complex model constraints materially affect the criterion. Generate under plausible alternatives and a null. Refit the exact planned model and test to each independent draw. For CFA/SEM distinguish power for a loading, path, group difference, or indirect effect from power for global fit or a prespecified model comparison. Plan using the relevant identification, estimator, group sizes, residuals, item thresholds and structural assumptions.
- For simulated designs retain all planned attempts, fit/convergence/admissibility failures, available tests/intervals, and eligible rejections or widths. Report conditional results and all-attempt results such as the probability of obtaining a usable rejection. Show null calibration, coverage when relevant, and Monte Carlo uncertainty. Resolve borderline decisions with enough replications and a final confirmation near the chosen feasible design.
- For a one-dimensional simulated target with a credible monotone crossing, see [SimSolve and integer confirmation](references/simsolve.md). Use a grid when feasibility changes discontinuously or there may be several crossings.

Report the feasible integer design and the achieved criterion under each key assumption. For sensitivity, plot power or interval width against feasible sample sizes with the target marked. Label total versus per-arm size and distinguish clusters from observations. Show Monte Carlo uncertainty for simulated points and flag unresolved threshold crossings. Avoid transferring a numerical sample size from a worked example to another design. Use the simulation design and execution guidance for larger runs and tests of the computation. [Lakens (2022)](https://doi.org/10.1525/collabra.33267), [Muthén and Muthén (2002)](https://doi.org/10.1207/S15328007SEM0904_8), [Morris, White and Crowther (2019)](https://doi.org/10.1002/sim.8086)
