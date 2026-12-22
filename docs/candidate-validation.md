# Local integration checks for the twelve plugins

This record covers the working source described in the [source map](roadmap.md). The candidate is a snapshot for review. Each plugin retains its independent release cycle. Public catalog pins and installed copies remain separate from this evidence.

## What informed the changes

Read-only sampling of teaching materials, research projects, consulting analyses, institutional workflows and graduate exercises informed task selection. Editions and dates were used where identifiable. Repeated workflows included survey eligibility, multi-table joins, adjusted categorical comparisons, latent scaling, item precision, shared plotting scales and environment handoffs. Frequency of use did not determine methodological validity. The examples use synthetic or public package data. No private analysis was executed to validate the candidate.

The specialist references link to source papers and package documentation at the point of use. Keep the executable examples, limitations and assumptions there. This record identifies what was tested.

## Linux checks

Use a disposable checkout with R 4.6.2 or a compatible environment. Run each test in a fresh R process. For the simulation tests use the plugin as the working directory. For the other tests use the repository root, passing `plugins/r-applied-analysis` as the argument to its `missing.R` and `numerical-validation.R` runners. Supply Pandoc through PATH or RSTUDIO_PANDOC for R Markdown. The synthesis checks need metafor and metadat. Package and project checks may build or restore packages in temporary directories.

| Scope | Cases exercised | Limits |
| --- | --- | --- |
| Data preparation | Synthetic imports and repeated submissions, conflicting keys, eligibility and response runs | Flags require review before exclusions |
| Applied methods | Descriptive and survey regression cases, ordinal and nominal examples, imputation and pooling, Gaussian and binary mixed models | Separate methods do not validate joint survey, MI and mixed inference |
| Measurement | Continuous and four-category invariance, deliberate violations, IRT calibration and scoring, [linking and score conversion](../plugins/r-psychometrics/docs/validation.md#linking-and-score-conversion-on-simulated-forms), anchored DIF, general factors and structural ESEM | Binary invariance is documented only following a gradient warning. Fixed anchors do not validate purification or interchangeability. A simulated invariant item also flagged in the DIF family |
| Simulation | Replay and failure accounting, exact sample moments, teaching scenarios, precision, power, a 120-attempt latent model pilot and [advanced SimDesign checks](../plugins/r-simulation-methods/docs/validation.md#advanced-simdesign-execution) | Small runs check accounting and uncertainty. Local processes and emulated job IDs leave scheduler and external engine deployment unverified |
| Synthesis | Independent effects, sampling variances, nested school effects and prediction intervals | Shared-sample covariance needs separate justification |
| Communication | Editable figures, percentage and model tables, R Markdown HTML and DOCX, knitted Markdown | Standalone plot PDF checked separately. Native Word and R Markdown PDF remain unverified |
| Project and package | Planning examples, isolated project restoration, package tests, build, check without PDF manual, installed export and reference site | No public submission or cross-platform claim |

The R suite comprises the executable files under `plugins/*/tests/` excluding the shared helper `reference-code.R`, plus root `tests/*.R` excluding the fixture generator `worked-example-inputs.R`. Use the original test paths inside the checkout. The tests sample supported procedures and do not exhaust every method combination.

## Behavioral evidence and remaining decisions

Two independent analysis requests used public package data and explicitly pointed to local skills. The incomplete-data case preserved separate fits, scalar pooling and a complete-case comparison. The repeated-measures case estimated a varying slope and examined influential participants. Both ran. Both also exposed excess verification code, particularly optimizer internals in the second case. The corresponding instructions now distinguish verification from the interactive output. These runs precede that clarification. They do not measure automatic activation, a causal improvement or the frequency of these issues.

Two further requests after the clarification used different public data. A longitudinal age-by-group interaction retained the mixed model, intervals and a sensitivity analysis without optimizer internals. An air-quality analysis retained imputation diagnostics and an explicit comparison of slopes, without the routine imputation event log. Both ran. The imputation script still builds a custom comparison and is longer than a basic inspection. Different datasets and questions preclude attributing the difference to the changes alone.

A separate visualization request suggested three pies for comparing resolution rates at three schools. A fresh agent using the local skills chose aligned bars with percentages and resolved/total counts. The displayed gap was 2.1 percentage points based on unrounded fractions. This is a single prompted example. Reader comprehension and automatic skill selection remain untested.

The method review compared log-Wald variance recovery, Fisher z and back-transformed confidence and prediction limits with independent calculations using metafor 5.2-1. It also checked a native forest display. The installed package exercise checks ordinary exports, S3 printing and coefficient extraction, and a shared helper. The optional cpp11 example was compiled separately and compared with R on empty, finite and nonfinite inputs. These checks do not cover Rust integration, S4, R6, S7 or submission to CRAN.

The graphics checks include named colours, line patterns and shapes, the final two labels of a converging trend, shared category order, zero baselines, and the difference between regional rates and volumes. Review included colour, simulated deuteranopia, grayscale and a rendered two-panel PDF. These checks do not certify accessibility across media.

The local-path review catalog was unpacked and installed in a temporary Codex profile. All twelve plugins were enabled and all 32 skill entry files matched the source. Claude validated the local catalog and twelve manifests. Antigravity validated the six available adapters. A separate formatting pass checked 202 fenced R examples with Air, including the agent-only replay example. This verifies formatting and packaging separately from numerical behavior.

These checks covered local source. They did not measure automatic skill selection across hosts or establish how well the results transfer to new tasks. See the [release process](release-process.md) for verification of tagged plugins and public catalogs.

## Linking and simulation comparison

On 2026-12-19, three matched exercises used fresh sessions with identical inputs per exercise, the same model settings and local R access. Sessions had either no guides, the nine psychometrics and simulation skills at `fd6cadc` or the corresponding candidate skills. Agents chose from the supplied descriptions. Two development exercises informed the disk extraction guidance and the unequal population example. An earlier-guide answer reversed the population weights in one exercise.

The reserved exercise used the final ten-skill selection. It required a reverse Haebara lookup with ten unscored common items, a 60/40 population mixture, recovery of a mislabeled job among six SimDesign pieces and an unrelated frequency table. Each session had four minutes and ten shell calls. All three final scripts passed independent replay. The score equivalents matched direct integration of the ten scored items per form. Only the missing task was regenerated, and its records matched a clean run. Each group retained 15 attempts.

The candidate session used eight shell calls, the earlier guides and skill-free sessions ten each. Each reported one failed exploratory command. The skill-free session also corrected its initial population weight. One reserved exercise with tied outcomes establishes neither a consistent advantage nor a cost estimate. Provider usage was unavailable.

In a disposable Codex profile, both local plugins loaded with all ten skills enabled and all 45 files under their skill directories identical to source. Claude Code and Antigravity accepted both adapters with nonblocking icon notices. This check did not change the release catalogs.
