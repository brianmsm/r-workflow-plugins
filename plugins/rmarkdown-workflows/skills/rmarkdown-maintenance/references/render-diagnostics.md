# Diagnose a Classic R Markdown Render

## Find the failing stage

Reproduce the same entry point, format, parameters, and dependency versions in
a fresh process. Record R and package versions and the Pandoc that R Markdown
actually found. For a PDF failure, capture the failing LaTeX message and the
selected engine. For an IDE-versus-shell difference, compare the effective
settings and working directories.

At the R console, use `rmarkdown::find_pandoc()` and `sessionInfo()` for version
details. For a report whose entry point is `rmarkdown::render()`, retain
intermediates in a scratch copy. Run this call from the directory containing
your copy of the [example report](fuel-economy.Rmd) to stop after knitting.

```r
knitted <- rmarkdown::render(
  "fuel-economy.Rmd",
  run_pandoc = FALSE,
  clean = FALSE
)
knitted
```

Inspect the knitted Markdown for missing values, error output, missing figures,
or missing citation and cross-reference markers. If knitting succeeds and full
rendering fails, check Pandoc's messages, templates, bibliography and resources,
or the target format's toolchain. Capture logs locally. Keep report inputs and
intermediate outputs subject to the same access restrictions.

## Diagnose paths, options, and stale output

- **Paths and state.** By default, knitr evaluates chunks in the directory
  containing the document. Preserve any intentional `knit_root_dir` or
  `knitr::opts_knit$set(root.dir = ...)` contract. Check R file reads separately
  from Pandoc's resolution of assets such as templates and bibliographies.
  `output_dir` controls where the result is written. Relative writes made by R
  chunks still use the chunk working directory. Find where missing objects
  are defined or sourced before assuming an empty-session failure is a path error.
- **Format options.** Select an existing format by its string name, such as
  `"word_document"`, to use the document's YAML options. Passing a constructed
  format object bypasses those options. Check actual dependencies and behavior
  for the format, including HTML companion files, Word reference documents,
  LaTeX requirements, and interactive widgets.
- **Visibility and failures.** `include = FALSE` still evaluates a chunk.
  `echo = FALSE` hides the source, and `eval = FALSE` skips evaluation. Inspect
  suppressed warnings and messages in an authorized diagnostic run. Classic
  `render()` stops on chunk errors by default. Keep meaningful warnings and
  checks, such as case counts after exclusions and fit warnings that affect
  interpretation, in the diagnostic record or report as appropriate.
- **Cache.** Re-run with caching disabled in a scratch copy if the output may be
  stale. For a retained cache, check that it tracks upstream chunks, relevant
  parameter values and external inputs. For example, `cache.extra` can include
  the value or fingerprint of an input read by a cached chunk. Review each
  variant's result before reusing its cache.

See the [R Markdown render reference](https://pkgs.rstudio.com/rmarkdown/reference/render.html)
and [knitr chunk options](https://yihui.name/knitr/options/) for API behavior.
For the role of generated computations and authored interpretation in
reproducible reports, see [Kane, Jiang, and Urbanek (2022)](https://doi.org/10.18637/jss.v103.i08).
