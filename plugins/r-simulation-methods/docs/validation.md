# Initial Validation Evidence

Date: 2026-10-29. Scope: the first two skills and the original synthetic slope study. This is sanitized developer evidence, not a report from private research.

## Provenance and Authoring

- Work started on branch `epic/research-simulation-20261029` at `8068a4740976d77561fbd2750ebb48b309e0221b`, with a clean worktree.
- Only `plugins/r-simulation-methods/` was changed. Root documents, catalogs, other plugins, main, tags and releases were outside the write scope.
- Repository instructions, architecture, roadmap, naming/release rules, all four Research Methods EPIC documents, and the core research-coding skill were read before implementation.
- Local skill-creator and plugin-creator guidance was consulted before creating skills/manifests. The existing repository adapters and version policy took precedence over cloud/account defaults.
- The existing SimDesign-specific skill and relevant workflow, organization, diagnostics, validation and traceability references were read only. Rules were independently expressed and checked against primary sources/runtime behavior. No original template was copied.
- No private research script was executed. No private data, paths, filenames, variable names, code or study-specific results were included. The optional private research collections were not needed.
- Root was the only writer; delegated work was read-only review and bounded synthetic execution.

## Versions and Evidence Levels

| Component | Observed version / state | Evidence |
| --- | --- | --- |
| R | 4.6.1 (2026-06-24) | Executed clean-session Rscript calls |
| SimDesign | 2.28 installed | Formals/namespace inspection and executed behavior |
| Separate SimDesign source checkout | 2.25.4, commit `fa04a3e1a879604b1293ffffd2f4e6630d0ba64a` | Read-only code/docs review, not execution of that checkout |
| dplyr / tidyr | 1.2.1 / 1.3.2 | Study and tests |
| ggplot2 / scales | 4.0.3 / 1.4.0 | Display generation and image inspection |
| readr | 2.2.0 | CSV output |
| rsimsum | Not installed | Primary documentation only; no installation or runtime claim |
| Codex / Claude plugin adapters | Repository-compatible JSON at 0.0.0 | Syntax/types/paths reviewed; native host installation not tested |

Primary methodological sources: [Morris, White and Crowther (2019)](https://doi.org/10.1002/sim.8086) and [Chalmers and Adkins (2020)](https://doi.org/10.20982/tqmp.16.4.p248). Package references are linked at the point of use in the skills. Website versions do not replace the installed-version record.

Both skills passed the local official `quick_validate.py`. Both R files parsed. The structural validator checks syntax/naming and scaffold issues; it does not establish methodological correctness or native-host activation.

## Complete Small Study

The DGP is \(X\sim\mathrm{Bernoulli}(p)\), \(Y=0.5+0.7X+\epsilon\), \(\epsilon\sim N(0,1)\), with independent subjects and replications. It crosses n = 20/80 and p = .05/.50. Population parameters stay fixed. Both interval methods use the same native `lm(y ~ x)` estimate and SE; one uses \(t_{n-2}\), the other the normal critical value.

A three-replication pilot ran for two cells before the 500-attempt-per-cell study. The master seed was 87105, mapped with `genSeeds()`; the recorded RNG kind was L'Ecuyer-CMRG / Inversion / Rejection. All **2,000 planned attempts** remain in raw results. OLS rank failure is a scientific non-identification outcome, not iterative nonconvergence.

| n | Predictor prevalence | Attempts | Rank failures | Eligible estimates / intervals | Bias | RMSE | t coverage | Normal coverage | Joint available-and-covering, t |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 20 | .05 | 500 | 172 | 328 | .012457 | .872468 | .948171 | .942073 | .622 |
| 80 | .05 | 500 | 9 | 491 | -.008309 | .567036 | .953157 | .953157 | .936 |
| 20 | .50 | 500 | 0 | 500 | -.002635 | .459324 | .954000 | .940000 | .954 |
| 80 | .50 | 500 | 0 | 500 | -.000423 | .223526 | .948000 | .948000 | .948 |

Bias/RMSE use eligible estimates; conditional coverage uses available intervals. The final column uses all 500 attempts. Counts are not interchangeable.

| n | Prevalence | MCSE(bias) | MCSE(RMSE), delta | MCSE(t coverage) | MCSE(normal coverage) | MCSE(t joint rate) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 20 | .05 | .048243 | .037627 | .012240 | .012899 | .021685 |
| 80 | .05 | .025613 | .021709 | .009536 | .009536 | .010946 |
| 20 | .50 | .020562 | .015852 | .009368 | .010621 | .009368 |
| 80 | .50 | .010006 | .007862 | .009929 | .009929 | .009929 |

These are small-run results, not an adequately precise comparison for publication. In two cells no simulated interval changed coverage status between the two methods, giving an observed paired difference and plug-in MCSE of zero; this does not establish equal population coverage.

Independent analytical targets were:

| n | Prevalence | Failure probability | Conditional RMSE | t coverage | Normal coverage |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 20 | .05 | .358486 | .909146 | .95 | .934332 |
| 80 | .05 | .016515 | .583055 | .95 | .946428 |
| 20 | .50 | .000001907 | .460414 | .95 | .934332 |
| 80 | .50 | approximately \(1.65\times10^{-24}\) | .225055 | .95 | .946428 |

The conditional MSE was computed by taking the binomial-probability-weighted sum of \(n/[K(n-K)]\) over the nondegenerate binomial counts and dividing by their probability. Bias has target zero. The maximum absolute discrepancy across bias, RMSE, coverage and failure targets was **0.974811 Monte Carlo SE**, using theoretical Bernoulli variance for failure-rate checks. This stochastic agreement is a diagnostic; it is separate from exact arithmetic checks.

## Targeted Numerical and Engine Checks

The maintained [validation script](../tests/validate-simulation.R) checks consequential behavior rather than text matching:

| Case | Observed result |
| --- | --- |
| Raw record accounting | Exactly 500 per cell; expected failure counts retained; engine error/warning tables empty |
| Independent model calculation | Native slope/SE agree with a separate two-group mean-difference and pooled-variance calculation to \(10^{-12}\) |
| Different estimate/interval denominators | Hand fixture B = 4, eligible estimates = 3, eligible intervals = 2; bias = 0, RMSE = \(\sqrt{2/3}\), coverage = .5, joint rate = .25 |
| MCSE arithmetic | Hand fixture bias MCSE \(1/\sqrt3\), RMSE MCSE \(1/\sqrt{24}\), coverage MCSE \(\sqrt{.25/2}\) |
| All-unavailable cell | Zero eligible counts; bias/RMSE/conditional coverage are NA, joint rate zero; no accidental NaN summary |
| One estimate / zero RMSE | Sample-SD MCSE undefined for one value; delta RMSE MCSE undefined at RMSE zero |
| Native numeric-NA redraw | 12 retained records required 19 generated samples and 7 engine errors |
| Intentional NA retention | 12 attempts produced 12 records, including 4 NA results and no engine errors |
| Engine-error seed recovery | A stored error seed reproduced the previously discarded NA-producing draw after explicit retention was enabled |
| NA/NaN controls | Explicit `allow_na=TRUE, allow_nan=TRUE` retained NaN; allowing NA alone rejected it; explicit `allow_na=FALSE, allow_nan=TRUE` rejected it |
| Partial matching in 2.28 | Omitting `allow_na` while setting `allow_nan=TRUE` also enables NA retention through list `$` partial matching |
| Infinity | Numeric Inf is retained by native missing-value controls; scientific finiteness checks remain necessary |
| Unexpected exception | Strict `max_errors=1` / `stop_on_fatal=TRUE` stopped after one generation |
| Fatal row | A non-stopping fatal case had `FATAL_TERMINATION` while `SimErrors()` had zero rows |
| Warnings | Four warnings accompanied four retained records without redraw |
| Stored-result replay | RDS readback plus stored RNG states reproduced a valid record and a rank-failed record exactly |
| Local PSOCK after serial checks | Two workers, eight replications in two cells; repeated scientific outputs equal; stored parallel-record replay exact |
| Serial versus PSOCK | Scientific records **not equal** under the same condition seeds; no cross-backend identity claim |

The first engine-test draft incorrectly inferred from separate NA/NaN checks that `allow_nan=TRUE` alone must reject NaN. Execution disproved that inference. A targeted follow-up identified R list partial matching, and the reference/test were corrected before completion. The starter already specified both flags explicitly; its numerical results did not change.

The image device emitted host font-configuration messages. The PNG was created and visually inspected successfully. These messages are not SimDesign estimator warnings; no environment configuration was altered.

## Independent Review and Sampled Agent Behavior

An independent methodological reviewer checked the proposed DGP, natural identification failure, paired interval interpretation, analytical benchmarks, conditional denominators and MCSE formulas against primary literature. The reviewer endorsed this bounded design and did not recommend additional scope. This was source/formula review, not an independent execution or final-file audit.

A fresh evaluator read the two skills, their relevant references and the synthetic asset, without reading this validation document or other agents' analyses. It completed three realistic requests:

| Request | Observed behavior |
| --- | --- |
| Natural-language interval comparison, about 30% failures, coverage MCSE strictly below .005 | Selected the design skill; distinguished 1,901 eligible intervals at assumed .95 coverage from 2,716 expected attempts at .70 availability; offered fixed 3,000/15,000-attempt planning options with assumptions; preserved pairing and failure denominators. |
| Explicit execution/evaluation request with 40 records, 30 eligible estimates, 20 valid intervals and 18 covering | Used 30 for bias/RMSE, 20 for conditional coverage (.90), and 40 for joint availability-and-coverage (.45); returned NA for zero-RMSE delta MCSE; preserved the separately defined SE count and original replay identities. |
| Labelled CSV join and duplicate IDs, without simulation | Selected neither simulation skill; handed off to data preparation without adding replication machinery. |

The evaluator's arithmetic/implementation response and replay plan were reviewed. Its submitted R probe did not return usable output, so this evidence supports sampled routing, methodological response and code design, **not independently executed replay or serialization**. Its original read encountered the earlier NA/NaN statement; the final correction is supported by the primary execution recorded above. A short bootstrap-interval example clarified why interval eligibility need not require a reported model SE.

A separate delegated API audit also obtained no usable tool results before cancellation. It is recorded as **incomplete**, not as a second successful runtime audit. All executed SimDesign tests in this document are the primary writer's direct local executions. The source/formula review and fresh-agent behavior remain separate evidence levels. These cases do not establish native-host implicit activation, installation or broad multi-agent reproducibility.

## Reproduction and Remaining Limits

From the plugin directory:

```sh
Rscript --vanilla tests/validate-simulation.R
```

The script creates local ignored `output/` artifacts and records its validation summary in `output/validation.rds`. The study asset also preserves source fingerprint, full result object, raw rows, seeds, fixed objects, session metadata, CSVs and the display. Raw execution logs are not part of the public payload.

The original study tested local Linux, two-worker PSOCK with `use_mirai=FALSE`, one generator and one numeric analysis callback. Its RDS readback and seed replay did not test automatic restart. See [advanced SimDesign execution](#advanced-simdesign-execution) for the separate recovery and backend checks.

No statistical package was installed or upgraded. No push, tag, release or catalog mutation was performed. The initial small study and structural checks do not establish native host installation, universal automatic activation or scientific adequacy of a future domain study.

## Synthetic Data and Sample-Size Development Checks

Date: 2026-12-12. The two new skills passed the official `quick_validate.py`. The [R checks](../tests/synthetic-power.R) executed every R block in the new references with R 4.6.2, MASS 7.3.66 and lavaan 0.7.3.

- The mixed teaching fixture retained 120 observations per group, unique identifiers, bounded integer ages, a complete outcome and an incomplete follow-up. Regression estimates were within the specified check tolerances.
- The constrained MASS sample reproduced the specified mean and covariance to numerical tolerance. The ordinary draw had different moments. The ordinal generator retained four observed, ordered categories per item, and the continuous-response sample matched the specified variance and correlation structure within the test tolerances.
- The two-sample calculation gave 100 analyzable observations per arm and power of 0.803648. An independent noncentral t calculation reproduced the result and verified that 99 per arm fell short. The known-SD interval reached half-width 1.990042 at n = 97 and missed the criterion at n = 96. The expected-retention allowance yielded 115 recruits at 85% retention.
- The continuous two-factor CFA pilot retained all 120 attempts, with 30 usable tests in every cell. Under zero association it rejected in 1/30 draws for each of n = 150 and n = 300. Under association 0.30 it rejected in 23/30 and 30/30 draws, respectively. Their exact 95% Monte Carlo intervals were approximately [.58, .90] and [.88, 1.00]. Hand fixtures independently exercised partial and fully unavailable test denominators.

The pilot illustrates computation and reporting with a small replication budget. Its numerical evidence concerns these specific generators, the equal-variance t test, the known-SD interval and the continuous CFA fitted by ML. The optional semPower route is documentation-reviewed.

## Advanced SimDesign execution

On 2026-12-19 the [advanced checks](../tests/advanced-simdesign.R) ran from the plugin directory on Linux with R 4.6.2, SimDesign 2.28 and tibble 3.3.1. The checks use temporary directories and separate R processes.

- An interrupted study resumed after one completed row. All ten saved estimates and their condition identities matched a fresh run. Recomputing the summary reproduced both RMSEs. Separate inspection exposed incorrect condition labels with `SimResults(disk, which = 2)` and a missing results path after resume. Reading numbered files with `SimRead()` recovered the stored conditions.
- Five tasks with manual or emulated Slurm IDs produced 12 records in each of two conditions. Checks rejected a missing piece, a renamed copy with the right count and wrong stream, and a repeated basename across directories. A rerun of one ID reproduced its estimates. Pooling the accepted files reproduced RMSE computed directly from all attempts.
- A second R process reproduced the six in-process estimates. Nonzero exit, missing output and malformed output stopped the example. `SimSolve()` located the neighborhood of the known-SD power crossing. Analytical power was 0.79415 at 38 observations and 0.80321 at 39.

Separate local probes used two conditions with six attempts each. Serial, two-worker PSOCK and two-worker mirai 2.7.3 runs each retained 12 distinct RNG states. With future 1.80.0 and future.apply 1.21.0, adjacent condition streams repeated exactly between runs but yielded seven distinct states across the 12 attempts. Reserving six streams per condition yielded 12 distinct states in both sequential and two-worker multisession plans. The automated test checks the latter allocation with the sequential plan when both future packages are available.

These tests cover local processes and recovery between completed rows. Submission to a real scheduler, transfer between machines, recovery within a row, Mplus and CmdStan execution remain unverified.
