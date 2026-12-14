---
name: r-analytic-coding-principles
description: "Use when creating or revising analytical or classroom R code (.R, .Rmd, .qmd). Write readable interactive scripts, keep models and figures editable, resolve package conflicts, and simplify checks without changing results."
---

# R Analytic Coding Principles

Write for a researcher running and changing one block at a time. Favor a sequence a newcomer can follow even when it takes more lines. Preserve the scientific method and choose the table style for the task.

Check the study root for `RESEARCH.md` and personal overrides in `RESEARCH.local.md` when present. Apply agreed preferences within the request. With `guidance: guided`, explain steps and consult on material choices. With `concise`, give decisions and outcomes. With `code: hide`, omit code from the reply while keeping the work reproducible and limitations visible.

## When editing or teaching

- **Existing work.** Inspect surrounding source and downstream uses before editing. Keep the change local. Preserve substantive intermediate objects and diagnostics even if nothing consumes them later. Ask before removing substantive work. Identify the formulas, method settings, seeds, joins, case selection, missingness rules, levels and output fields to [compare after editing](references/verification-and-guardrails.md#verify-analytical-equivalence-after-edits).
- **Learners will run the code.** Check predecessor lessons and follow the [classroom conventions](references/classroom-r-scripts.md).
- **Documents.** Preserve required setup, raw YAML, chunk labels, options, visibility, prose and citations. Use publishing guidance for placement.

Use domain guidance for statistical decisions and package-development guidance for APIs. These coding defaults work independently.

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

Try the ordinary call on the supplied inputs first. Keep required inputs and options that change the method, meaning or execution, including explicit settings taught or essential for replication. Briefly explain consequential defaults.

**Use documented interfaces throughout, including verification.** Check class methods and specialist helpers before rebuilding a quantity or display. Once a result matches the target, use it directly. Never recalculate it for reassurance. Reserve independent arithmetic for an explicit audit, teaching, a different estimand or a concrete discrepancy. Select named terms, groups or documented components. If access is unclear, [check the public interface](references/verification-and-guardrails.md#read-results-through-the-public-interface). Never rely on private slots, undocumented attributes or fields, package internals or parsed console output.

**Choose the table idiom before writing.** Follow an explicit task request within its scope, including a request for strict consistency. Then follow required project style. Preserve the idiom of existing code in scoped edits. For new work, use the project's preferred style, then established conventions, then tidyverse. Read optional [project settings](references/research-first-coding-style.md#choose-the-table-idiom) when present. Keep semantics, analytical calls, and required API types intact in every style.

When using tidyverse for table work:

- Create tables with `tibble()` and read CSVs with `read_csv()`. Compare imports with the source and dictionary. Protect distinctions the reader would lose on import. Otherwise transform after reading.
- Pipe into dplyr and tidyr with one verb per line and two spaces of indentation. Prefer `filter()`, `select()`, `mutate(across(...))` and `drop_na()` over subsetting, column assignment and loops. Prefer a longer, traceable transformation when a shorter expression hides eligibility, grouping or the denominator. Retain direct numerical functions, matrix operations and class-specific methods where appropriate.

**Set up only what the reader needs.** Start with the work or a one-line purpose. Mention unusual prerequisites where they matter. Omit installation, environment discovery, working-directory instructions, obvious run order, CLI controls and progress banners. Share objects across numbered scripts in one session. Write files for a requested product or an actual external dependency.

Attach a frequently used package once with `library(pkg)` on its own line. For occasional use write `pkg::fun()` without attaching. Never qualify functions or data already available by default or attachment unless a real conflict requires it. Keep the frequent binding bare where possible. Before changing lookup or attachment order with multiple packages, masking, re-exports or uncertain resolution, [check package conflicts](references/package-conflicts.md). Keep uncertain qualifiers until verified.

## Verify separately and deliver the decision

Check inputs, warnings, assumptions, fit and returned values in the verification session. Investigate failures. Decide what the reader needs to reproduce, assess or change a conclusion.

| What does the check decide? | What belongs in the script? |
| --- | --- |
| Did the call work on these inputs? | Leave technical probes in verification. Never protect a verified interactive call with hypothetical `if`, `stop()`, `stopifnot()`, `tryCatch()` or substitute results. |
| Which observations or responses count, or how does an adaptive method proceed? | Preserve the conditions that implement the rule and make the sample and exclusions recoverable. |
| Can the reader judge the result? | Follow the method's diagnostic guidance. Supply any missing count, plot or [diagnostic evidence](references/verification-and-guardrails.md#where-diagnostic-evidence-belongs) beside the decision and explain what to inspect. If a necessary diagnostic cannot run, preserve its call and flag the unresolved decision. |
| Must the workflow reject incoming data? | Keep required validation and rejection rules for explicit or established workflows. A problem in this dataset alone creates no future rule. |

Resolve **“if appropriate”** on the supplied data. Explain the basis beside the direct calculation and leave changing estimates in the output. If unsupported, explain why and comment out any useful future call. If approval or evidence is pending, defer only the affected step.

### Review the exact handoff

1. Remove temporary scaffolding and check consistency with the chosen table idiom. For each standalone script containing `::` with trusted package setup, run `Rscript --vanilla <skill-dir>/scripts/review-bindings.R <file.R>` in a fresh process. Use the [binding probe](scripts/review-bindings.R) and [verify lookup](references/verification-and-guardrails.md#check-bindings-in-a-fresh-process) before removing prefixes, including re-exports and automatically attached dependencies.
2. For new standalone scripts, break after the first pipe and after `(` in dense calls. Use the project formatter or `air format` on those files when available, otherwise format by hand.
3. After formatting each new or edited standalone interactive `.R` file, run `Rscript --vanilla <skill-dir>/scripts/review-script.R <file.R>` with the [bundled checker](scripts/review-script.R). Pass `--project=DIR` when you know the study root, especially for a study inside a larger repository. Use `--style=tidyverse` or `--style=neutral` when the resolved task or file style differs from the checker default for that project. Correct avoidable findings in scope and rerun after the last edit. [Review manually](references/verification-and-guardrails.md#review-the-final-file) if unavailable. Account for every retained finding by file and reason. Preserve analytical meaning, substantive evidence and project requirements.
4. Replay the reader's unchanged blocks. Never gate them with `if (interactive())`. For console replay use `source(path, print.eval = TRUE)` on a temporary device in a disposable session. Keep verification devices outside the script. For required exports also [test the intended execution mode](references/verification-and-guardrails.md#replay-the-unchanged-script). Open every fresh export after the final run and inspect the actual pages or images against the request.
5. Verify final values, sample sizes and denominators. For edits check each affected field's source in the actual object and compare affected results. Disclose material warnings and gaps in execution or comparison.
