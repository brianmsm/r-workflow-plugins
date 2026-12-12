---
name: r-analytic-coding-principles
description: "Use when creating or revising analytical or classroom R code (.R, .Rmd, .qmd). Write readable interactive scripts, keep models and figures editable, resolve package conflicts, and simplify checks without changing results."
---

# R Analytic Coding Principles

Write for a researcher new to R who will run one block at a time and edit the next one. **Keep the method intact. Prefer the easiest correct code to read, even when it takes more lines.** Follow the user's requirements, the project's execution contract and existing conventions first.

## Start with the question the reader wants answered

Keep the input, analytical decision and immediate inspection close together. For a regression where the reader wants coefficient intervals and model fit, a complete inspection can be this short when the packages support the model and the required inference.

```r
fit <- lm(mpg ~ wt + hp, data = mtcars)
parameters::model_parameters(fit)
performance::model_performance(fit)
```

- **Keep what the researcher will work with.** Name the fit, a derived dataset or a finding worth reopening, such as conflicting records. Show a one-time result directly. Use a bare expression in an interactive block. Reserve `print()` for a display option or a context that needs it.
- **Give each display a purpose.** A native `summary()` may suffice. Prefer an existing, readable display to collecting fields and assembling a table by hand. Add another view only for a distinct need, such as comparing fits on a common sample. Limit custom tables to the part of the task that calls for one. If the denominator matters and the output omits it, show a common one once or keep differing denominators beside their estimates.
- **Keep choices editable.** Put each specification beside its fit, each plot beside its geoms, scales, labels and theme, and comparisons after the fits. Repeat independently editable calls. Share stable mechanics only when they clarify the work. Iteration belongs in systematic tasks such as simulation.

## Use the simplest call that works on these data

1. **Check the ordinary call first.** Keep required inputs and settings that affect the requested method, meaning or execution. For each extra option, identify what the reader would lose without it. Explain consequential defaults briefly. Preserve explicit settings that are taught or essential for replication.
2. **Prefer tidyverse for new tabular work** when available and suitable. Verify an ordinary `readr::read_csv()` against the source and dictionary. Protect distinctions that would be lost on import. Otherwise classify or transform values in a separate, readable step. Pipe the table into direct verbs such as `count()`, `pivot_longer()` and `summarise()`. Put every stage, including the first, on its own line with two spaces of indentation. Use familiar R functions such as `rowSums()`, `lm()` and `glm()` directly where clearer.
3. **Start with the work or a one-line purpose.** Attach frequently used packages with one literal `library(pkg)` per line. Use `pkg::fun()` for occasional add-on calls and real conflicts. Omit installation, environment discovery, working-directory instructions, obvious run order, CLI controls and progress banners. Mention a non-obvious prerequisite where it matters. Share objects across numbered scripts in the same session. Write files for a requested product or an actual external dependency.

## Verify separately and deliver the decision

- **Make the evidence reproducible from the script.** Can the reader recover the sample, exclusions and evidence behind your interpretation by running these blocks? Keep the relevant count, plot or diagnostic beside the decision when the main output omits it. Explain what to examine. Follow the method's diagnostic guidance even when a short display looks convincing.
- **Verify the same blocks the reader will run.** Write one sequence for the R console. Show results directly and draw plots on the current device. Keep launch-mode branches out of the analysis. Capture output and graphics for testing in your own session. Check inputs, warnings, assumptions, fit and returned values there. Investigate failures. If a necessary diagnostic cannot run, preserve the call and flag the unresolved decision.
- **Never guard a verified call against hypothetical failures in interactive scripts.** Omit protective `if`, `stop()`, `stopifnot()`, `tryCatch()` and substitute results. Preserve conditions that define observations, scores or an adaptive method. Keep required validation and rejection rules in workflows that explicitly depend on them.
- **Resolve “if appropriate” on the supplied data.** Explain the basis beside the direct calculation. If unsupported, state the reason and leave any useful future call commented. If approval or evidence is pending, defer that step and keep independent work usable. Put changing estimates in the output.
- **Review the exact handoff.** Remove temporary scaffolding. For new standalone scripts use the project formatter or `air format` on those files when available, otherwise format by hand. Inspect the layout. Recheck the delivered version, including results, sample sizes and denominators. Report material decisions, warnings and any execution gaps.

## When editing or teaching

Inspect the surrounding source and downstream uses. Keep edits local. Preserve substantive intermediate objects, diagnostics, output fields, formulas, case selection, missingness, joins, levels, seeds and method settings. Verify where fields come from and compare affected values. Ask before removing substantive work. Preserve required setup, raw YAML, chunk labels, options, prose, citations and visibility in documents.

Open only the relevant detail.

- [Research scripts](references/research-first-coding-style.md) for model and figure layout, setup and formatting.
- [Package conflicts](references/package-conflicts.md) before changing namespaces or attachment order. Verify the actual binding or keep the qualifier.
- [Verification](references/verification-and-guardrails.md) for integrity checks, edits and existing validation requirements.
- [Classroom scripts](references/classroom-r-scripts.md) for code learners execute.

Use domain guidance for statistical decisions, publishing guidance for documents and package-development guidance for APIs. This skill works independently.
