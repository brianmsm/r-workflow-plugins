---
name: rmarkdown-maintenance
description: Maintain or troubleshoot classic R Markdown (.Rmd) reports, render parameterized versions, and inventory legacy behavior for a Quarto migration handoff.
---

# Maintain Classic R Markdown

## Preserve the render contract

1. Identify the actual entry point and requested output. Check YAML `output`,
   shared `_output.yml`, the render call or IDE Knit settings, and any project
   renderer. For example, a bookdown project's baseline may come from its book
   renderer. Follow the established entry point for custom formats and runtimes.
2. Read the relevant setup, chunk labels and options, child documents, sourced R
   files, inputs, citations, and templates. Keep the existing sample, models,
   diagnostic evidence, and output visibility while making targeted edits.
   Keep analytical blocks editable with the relevant calculation and output together.
3. If execution is authorized, reproduce the requested format in a fresh R
   process with the project's dependencies and working directory. To isolate
   writes during a comparison, render an authorized scratch copy that preserves
   the needed project structure. A fresh process helps expose
   dependencies on the interactive workspace. Inspect the artifact for the
   affected results, figures, tables, references, and layout. Record which
   parameters, formats, and toolchain were actually checked.

Use the [render diagnostics](references/render-diagnostics.md) when a report
fails, uses stale results, or behaves differently across sessions or formats.

## Render a parameter variant

Declare defaults under `params` in YAML and read them as `params$name` in the
report. Quote values intended to stay strings if YAML could parse them as
numbers, dates, or booleans. Keep override names aligned with the declarations.
Show the selected value where readers need to know which report they have.

Copy [fuel-economy.Rmd](references/fuel-economy.Rmd) to a scratch directory and
run these calls from that directory in a fresh R session with `rmarkdown` and
Pandoc available. The YAML default selects four cylinders.

```r
rmarkdown::render("fuel-economy.Rmd")
rmarkdown::render(
  "fuel-economy.Rmd",
  params = list(cylinders = 6),
  output_file = "fuel-economy-six.html"
)
```

For repeated variants, use distinct output paths and check the selected group,
denominator, and key results in representative outputs. If the workflow accepts
parameter values from outside the report, keep validation at that entry point,
especially for values that select inputs or name files. See the
[R Markdown parameters guide](https://rmarkdown.rstudio.com/lesson-6) and
[`render()` reference](https://pkgs.rstudio.com/rmarkdown/reference/render.html).

## Hand off a Quarto migration

On request, capture a baseline for each required format and representative
parameter set using the classic entry point. Pass along commands, dependencies,
and results that must match, such as sample counts, estimates, figures,
captions, references, and required template behavior. Flag custom R output
formats, Shiny runtimes, YAML expressions, includes, and book or site
configuration for explicit mapping. Keep the original `.Rmd` and its baseline
available during the comparison.

Hand target authoring and rendering to the Quarto workflow. For simple knitr
reports, Quarto uses the same `params` YAML and R list, with different render
arguments. Compare observed behavior before calling the migration complete.
See Quarto's [R Markdown FAQ](https://quarto.org/docs/faq/rmarkdown.html) and
[parameter documentation](https://quarto.org/docs/computations/parameters.html).
