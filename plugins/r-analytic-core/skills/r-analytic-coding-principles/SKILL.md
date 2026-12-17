---
name: r-analytic-coding-principles
description: "Use when creating or revising analytical or classroom R code (.R, .Rmd, .qmd). Write readable interactive scripts, keep models and figures editable, resolve package conflicts, and simplify checks without changing results."
---

# R Analytic Coding Principles

Write for a researcher running and changing one block at a time. Favor a sequence a newcomer can follow even when it takes more lines. Preserve the scientific method and choose the table style for the task.

Check the study root for `RESEARCH.md` and personal overrides in `RESEARCH.local.md` when present. Apply agreed preferences within the request. With `guidance: guided`, explain steps and consult on material choices. With `concise`, give decisions and outcomes. With `code: hide`, omit code from the reply while keeping the work reproducible and limitations visible.

**Before using a package**, check loadability in the intended R environment outside the script. If the study has a pending tool check, use `r-research-init` when available without repeating intake.

**If a required package is missing, ask directly.** Include the decision in the reply if still open. For example, “May I install lavaan for the CFA using your usual R settings? Yes, skip or choose another library?” Honor prior approval or refusal. For approved installs in ordinary projects, use `install.packages()` with package names alone in the normally configured R session. Preserve repository, binary and library defaults. Respect managed environments. [Resolve missing dependencies](references/research-first-coding-style.md#missing-packages) before changing the approach. Never replace a supported call with a workaround solely because its package is missing, even to report a number in chat.

## When editing or teaching

- **Existing work.** Inspect surrounding source and downstream uses before editing. Keep the change local. Preserve substantive intermediate objects and diagnostics even if nothing consumes them later. Ask before removing substantive work. Identify the formulas, method settings, seeds, joins, case selection, missingness rules, levels and output fields to [compare after editing](references/verification-and-guardrails.md#verify-analytical-equivalence-after-edits).
- **Learners will run the code.** Check predecessor lessons and follow the [classroom conventions](references/classroom-r-scripts.md).
- **Documents.** Preserve required setup, raw YAML, chunk labels, options, visibility, prose and citations. Use publishing guidance for placement.

Use domain guidance for statistical decisions and package-development guidance for APIs. These coding defaults work independently. For requests to configure Core for one or all projects, consult `r-research-init` when available. Distinguish installing Core from adding a standing instruction to use it.

## Start with the question the reader wants answered

Put shared preparation first. Keep each editable formula with its native fit and immediate inspection, each plot with its layers, and comparisons after the fits. Repeat independently editable calls. Share stable mechanics for systematic work such as simulation. See [research scripts](references/research-first-coding-style.md) for alternative layouts, helpers and formatting.

For coefficient intervals and model fit, these two displays answer different questions.

```r
fit <- lm(mpg ~ wt + hp, data = mtcars)
parameters::model_parameters(fit)
performance::model_performance(fit)
```

- **Choose a supported display.** Start with a native summary or readable package result. Check class support, inference, sample and scale. Add a comparison or custom table only for a distinct need. Give a relevant common denominator once and differing denominators beside their estimates.
- **Name what merits reopening**, such as derived data, conflicting records or a fit. At the interactive top level show a one-time result with the call itself or a bare object name. Never add `print()` just to display it. Keep display controls such as `print(results, n = 30)` for a longer tibble view and explicit printing where auto-display is absent, such as a ggplot inside a loop.
- **Choose the destination.** Draw an interactive plot once on the current device. A draft file device alone does not establish an export requirement. Preserve requested files and established project outputs, including both destinations when needed. For a requested research figure or reader-facing table use `r-research-visualization` or `r-statistical-tables` when available.

## Use the simplest call that works on these data

Start with the documented package call on the supplied data. Check that its inputs, defaults and returned quantity match the question. When they do, trust that behavior and deliver the call directly. Omit arguments that repeat defaults unless teaching a setting or pinning it for replication. Explain consequential defaults briefly.

**Use documented interfaces throughout, including verification.** Check class methods and specialist helpers before rebuilding a quantity or display. Reserve independent arithmetic for an audit, teaching, a different estimand or a concrete limitation. Select named terms, groups or documented components. If access is unclear, [check the public interface](references/verification-and-guardrails.md#read-results-through-the-public-interface). Never rely on private slots, undocumented attributes or fields, package internals or parsed console output.

**Default to tidyverse throughout new table work.** Follow explicit task requests first, then required [project settings](references/research-first-coding-style.md#choose-the-table-idiom). Preserve the idiom of edited code. For new work, project preferences and then established conventions override the default. A base `data.frame` input, a simulation fixture or your own draft does not establish a project convention. Keep semantics, analytical calls and required API types intact.

When using tidyverse for table work:

- Create tables with `tibble()` and read CSVs with `read_csv()`. Compare imports with the source and dictionary. Protect distinctions the reader would lose on import. Otherwise transform after reading.
- Pipe into dplyr and tidyr with one verb per line and two spaces of indentation. Prefer `filter()`, `select()`, `mutate(across(...))` and `drop_na()` over subsetting, column assignment and loops. Prefer a longer, traceable transformation when a shorter expression hides eligibility, grouping or the denominator. Retain direct numerical functions, matrix operations and class-specific methods where appropriate.

**Set up only what the reader needs.** Start with the work or a one-line purpose. Mention unusual prerequisites where they matter. Omit installation, environment discovery, working-directory instructions, obvious run order, CLI controls and progress banners. Share objects in memory for continuous exploration. When a stage must run separately, load its packages and read its declared input there. Save only the intermediate needed to resume when no suitable input is available. File numbering alone does not require an export. Preserve requested products and external dependencies.

Attach a frequently used package once with `library(pkg)` on its own line. For occasional use write `pkg::fun()` without attaching. Never qualify functions or data already available by default or attachment unless a real conflict requires it. Keep the frequent binding bare where possible. Before changing lookup or attachment order with multiple packages, masking, re-exports or uncertain resolution, [check package conflicts](references/package-conflicts.md). Keep uncertain qualifiers until verified.

## Verify separately and deliver the decision

For a one-off analysis, write the direct calculation for the data as described. If only example data are available, test on the example and state what remains unverified. Prefer a documented option that keeps the requested quantity intact on the actual data. Let native errors surface. If the method could still substitute a different quantity, check that specific condition or defer the estimate.

Check inputs, warnings, assumptions, fit and returned values in the verification session. Investigate failures there. Keep evidence the reader needs to reproduce, assess or change a conclusion.

| What does the check decide? | What belongs in the script? |
| --- | --- |
| Did the actual inputs and call pass inspection? | Keep probes and cross-checks in verification. Never turn a passed check into an `if`, `stop()`, `stopifnot()` or `tryCatch()` in the analysis. A failure only on invented inputs is no reason to replace, wrap or duplicate a working call. |
| Which observations or responses count, or how does an adaptive method proceed? | Preserve the conditions that implement the rule and make the sample and exclusions recoverable. |
| Can the reader judge the result? | Follow the method's diagnostic guidance. Supply any missing count, plot or [diagnostic evidence](references/verification-and-guardrails.md#where-diagnostic-evidence-belongs) beside the decision and explain what to inspect. If a necessary diagnostic cannot run, preserve its call and flag the unresolved decision. |
| Does the workflow require validation of new inputs? | Keep validation, rejection and recovery rules required by the requested or established workflow. A problem in this dataset alone creates no future rule. |

Resolve **“if appropriate”** on the supplied data. Explain the basis beside the direct calculation and leave changing estimates in the output. If unsupported, explain why and comment out any useful future call. If approval or evidence is pending, defer only the affected step.

### Review the exact handoff

1. Remove temporary scaffolding and check consistency with the chosen table idiom. For each standalone script containing `::` with trusted package setup, run `Rscript --vanilla <skill-dir>/scripts/review-bindings.R <file.R>` in a fresh process. Use the [binding probe](scripts/review-bindings.R) and [verify lookup](references/verification-and-guardrails.md#check-bindings-in-a-fresh-process) before removing prefixes, including re-exports and automatically attached dependencies.
2. For new standalone scripts, break after the first pipe and after `(` in dense calls. Use the project formatter or `air format` on those files when available, otherwise format by hand.
3. After formatting each new or edited standalone interactive `.R` file, run `Rscript --vanilla <skill-dir>/scripts/review-script.R --project=DIR <file.R>` with the [bundled checker](scripts/review-script.R). Pass the study root for nested manuscripts or repositories. Omit `--project` only when the nearest project boundary is unambiguous. Let the checker read settings. Use a [style override](references/verification-and-guardrails.md#review-the-final-file) only for an independent task or project constraint, never to match your draft. Override a required style only for an explicit user exception. Correct avoidable findings and rerun after the last edit. Review manually if unavailable. Account for retained findings by file and reason.
4. Replay the reader's unchanged blocks in the promised session or sessions. Never gate them with `if (interactive())`. For console replay use `source(path, print.eval = TRUE)` on a temporary device in a disposable session. Keep verification devices outside the script. For required exports also [test the intended execution mode](references/verification-and-guardrails.md#replay-the-unchanged-script). Open every fresh export after the final run and inspect the actual pages or images against the request.
5. Verify final values, sample sizes and denominators. For edits check each affected field's source in the actual object and compare affected results. Disclose material warnings and gaps in execution or comparison.
