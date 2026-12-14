# R Markdown Workflows

**Release 0.1.0** · `rmarkdown-workflows-v0.1.0`

Maintain classic R Markdown (`.Rmd`) reports. The
[maintenance skill](skills/rmarkdown-maintenance/SKILL.md) covers existing render
contracts, parameter variants, output troubleshooting, and the source-side
handoff to a Quarto migration.

The [fuel economy example](skills/rmarkdown-maintenance/references/fuel-economy.Rmd)
uses R's built-in `mtcars` data. Copy it to a scratch directory and open it in
RStudio, or render it as shown in the skill. Rendering requires R, `rmarkdown`,
and Pandoc. Each additional output format can have its own toolchain.
For teaching context, see [Baumer et al. (2014)](https://doi.org/10.5070/T581020118).

Run the smoke test from the repository root with `rmarkdown`, `xml2`, and Pandoc
available. It renders in a temporary directory and inspects the results.

```sh
Rscript --vanilla tests/rmarkdown.R
```

If `rmarkdown::find_pandoc()` cannot find an installed Pandoc, set
`RSTUDIO_PANDOC` to the directory containing its executable for the test run.

See the [changelog](CHANGELOG.md) for the current scope.
