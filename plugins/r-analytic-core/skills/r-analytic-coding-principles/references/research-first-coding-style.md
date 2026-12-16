# Research-First R Coding Style

Use this reference when a researcher needs to **understand, revise, or rerun an individual analytical decision** in `.R`, `.Rmd`, or `.qmd`. These rules concern R code, not how reports should be formatted. Apply explicit user/project style choices before the defaults here.

## Contents

- [Researcher editability](#organize-by-the-researchers-next-edit) · [Minimal setup](#keep-setup-minimal-and-native) · [Visible analytical steps](#give-each-analytical-step-room) · [Intentional repetition](#copy-and-adapt-is-often-intentional)
- [Stable helpers](#helpers-stable-mechanism-versus-research-choice) · [Editable figures](#graphs-are-independent-analytical-displays)
- [Table idiom](#choose-the-table-idiom) · [Packages](#packages-and-namespace-style) · [Working modes](#modes-and-authoring-surfaces) · [Review](#review-questions)

## Organize by the Researcher's Next Edit

Group each editable specification with the fitting call and the inspection it supports. Put shared preparation upstream and comparisons downstream. For example, to examine how the temperature coefficient changes when solar radiation enters a regression, fit both models to the same observations.

```r
library(parameters)

days <- airquality |>
  tidyr::drop_na(Ozone, Temp, Solar.R)
nrow(days)

# Temperature ----
temperature <- lm(Ozone ~ Temp, data = days)
model_parameters(temperature)

# Adjust for solar radiation ----
adjusted <- lm(Ozone ~ Temp + Solar.R, data = days)
model_parameters(adjusted)

performance::compare_performance(
  temperature,
  adjusted,
  metrics = c("R2", "RMSE")
)
```

The count gives the common sample size. Each `model_parameters()` call shows the coefficients and intervals for that fit. The final call compares fit indices once. Check the sample and uncertainty method before interpreting results. The example illustrates layout and makes no claim that daily observations are independent.

A request for a descriptive table can coexist with a simple model display. Assemble a custom comparison when the available displays omit a required contrast or would obscure which observations contributed. For a single estimate, one fit and its output may suffice.

Apply the same organization to a `lavaan` model. Keep the syntax string, `cfa()` and immediate summary together. A shared definition belongs upstream when several fits deliberately depend on it. In documents, keep related chunks next to the relevant narrative. A section can depend on clearly defined upstream objects. Check that the entire source runs in order.

## Keep Setup Minimal and Native

Start with a short purpose if useful, then attach frequently used packages and read shared inputs. Keep recoding, fit-specific preparation and outputs near the question they serve. Reserve new chunks for meaningful activities.

Omit package checks, automatic installation, `renv::restore()`, library-path discovery, OS or locale probes, `setwd()`, file searches and generic preflight wrappers in an ordinary script. Investigate actual errors in the inspection session. Preserve setup the project relies on. For first-time students, a commented installation hint may help.

### Missing packages

Check only packages needed by the chosen calls in the intended R environment. Reuse a recent successful load. In a verification session, `requireNamespace("pkg", quietly = TRUE)` checks loadability. If it fails, inspect the load error and library paths. A missing dependency, incompatible version, wrong interpreter or blocked R process needs a different remedy from an absent package.

After approval, run `install.packages(c("lavaan", "semTools"))` for those missing packages outside the analysis. Use the intended session with its normal startup files. Avoid `--vanilla` for installation because it skips profiles. Leave `repos`, `type`, `lib` and dependency selection at their configured defaults. Never silently replace an institutional repository or switch to source builds.

Follow an explicit destination or an existing project manager first. For `renv`, use `r-research-project-handoff` if available. If a known shared destination exceeds consent, pause before writing. Otherwise investigate library paths and repository settings only when a warning, error or failed load warrants it. Ask before changing the source or installation scope.

Recheck loading and the intended call in the same project environment. If blocked or declined, keep the supported code and identify the unverified result. Continue independent work. Ask before switching methods or computing a substitute result, including one reported only in chat.

## Give Each Analytical Step Room

Use a familiar call with the fewest explicit arguments that preserve the required behavior. Inspect effective defaults on the actual inputs. For example, when a CSV reader preserves the needed identifiers and codes, import first and put the classification beside the result it supports.

```r
library(dplyr)

visits <- readr::read_csv("visits.csv")

visits |>
  mutate(status = coalesce(status, "Not recorded")) |>
  count(status)
```

This example assumes that every visit has an identifier alongside `status` and that all imported missing statuses mean the same thing. A completely empty line is different from a missing field on a recorded visit. Check row counts against the source. If the file contains distinct missing reasons or identifiers with meaningful leading zeros, protect the distinction at import before any information is lost. For a fit, retain settings that determine the requested estimator, variable treatment or sample. Describe relevant defaults in prose when readers need that information.

A few short stages can be easier to read than a single call with nested options. Give consequential transformations their own visible step. Keep temporary experiments with readers, arguments and checks in the inspection session.

## Copy-and-Adapt Is Often Intentional

When a researcher may want to change variables, estimator options, factor structure, axes, or visual emphasis separately, repeating native function calls gives them an immediately visible editing surface. Duplication is therefore not automatically a refactoring defect.

Default to explicit, named objects over one opaque list of models created with `lapply()`, `purrr::map()`, a dynamic formula factory, `cfa_safe()`, or `invariance_loop()` solely to eliminate near-identical code. This is particularly important when a model's formula and arguments are part of what the researcher is deciding.

When editing repeated blocks:

- Preserve meaningful differences rather than normalizing everything to one parameter set.
- Use descriptive, stable object and section names; avoid overwriting a previous model's object while comparing alternatives.
- If the same correction must apply to several blocks, inspect **every** affected block; warn about consequential divergence rather than assuming all differences are errors.
- If 30 outputs really are generated systematically and are not individually designed, loops and parameterized generation may be more appropriate. The criterion is **independent future editing**, not a fixed limit on repetition.

## Helpers: Stable Mechanism Versus Research Choice

A helper is usually a good trade when all of the following hold:

1. Its operation is truly stable across uses, not a convenient wrapper for specifications still being investigated.
2. Its interface is short, transparent, and easier to understand than the duplicated implementation.
3. The researcher is unlikely to need different behavior at each call site.
4. It does not conceal consequential model settings, selections, recodings, or display choices.

**Keep a result the reader will reopen.** Suppose an audit asks which participant records to review and how many submissions came from each site. With `submissions` containing `participant` and `site`, use a named object for the rows the reader will investigate and a direct count for the one-time view.

```r
library(dplyr)

repeated_records <- submissions |>
  filter(n() > 1, .by = participant)

repeated_records

submissions |>
  count(site)
```

This example assumes dplyr 1.1 or later and a complete participant key. A count of repeated rows and a count of people answer different questions. Preserve the relevant unit. If another step uses the site counts, give them a name too. Conversely, an object that merely collects the fields already visible in a model summary can usually be omitted from a new script.

A small custom helper remains useful for a **stable operation not provided by established tools**, such as a project-specific recoding or a genuinely new reporting quantity. Preserve the researcher's control over model settings and meaningful differences between analyses.

By contrast, avoid a convenience wrapper that hides `cfa(..., estimator = ..., ordered = ..., std.lv = ...)` when those choices are likely to vary. A researcher should not need to jump to the helper definition to discover what estimator was used.

**Exceptions:** production APIs, scheduled reporting with an explicit stable specification, Monte Carlo replication machinery, and intentionally exhaustive grids may benefit from functions, iteration, or declarative configurations. Follow the primary workflow instead of forcing research-first defaults into those tasks.

## Graphs Are Independent Analytical Displays

If each plot serves a distinct communication task, leave its `ggplot()`, geometries, scales, `labs()`, `theme()`, faceting, and annotation near the plot. A shared theme is compatible with per-plot edits; a wrapper hiding all aesthetics is not the default.

For two independent inspections of the built-in `iris` data, draw each plot in place. Name a plot when it will be revised, combined or exported as an object.

```r
library(ggplot2)

# Raw association ----
ggplot(iris, aes(x = Petal.Length, y = Sepal.Length)) +
  geom_point(alpha = 0.5) +
  labs(x = "Petal length (cm)", y = "Sepal length (cm)") +
  theme_minimal()

# Group comparison ----
ggplot(iris, aes(x = Species, y = Sepal.Length)) +
  geom_boxplot() +
  labs(x = "Species", y = "Sepal length (cm)") +
  theme_minimal()
```

Do not replace such displays with `make_plot(kind = ..., ...)` unless the researcher actually wants a consistent, automated family of figures. Distinguish shared constants from independent design decisions.

## Choose the Table Idiom

Apply the first applicable choice in order.

1. An explicit task request applies within the requested scope. If it overrides a project requirement, identify the conflict and keep the override local to the task. A strict style request applies across the relevant tabular operations and allows native interfaces where method or API semantics require them.
2. Follow required project style, including `style-policy: require` paired with a declared `table-style`.
3. Preserve the existing file's idiom in scoped edits, including intentional mixtures.
4. For new work, use the project's preferred table style, then the established project conventions, then tidyverse where it fits. A `neutral` setting leaves the choice of tools to the individual operation, guided by project conventions and the required semantics.

Project settings are optional and work without other plugins. In the project root, `RESEARCH.md` may include one exact `research-settings-v1` fenced block. `RESEARCH.local.md` in the same directory may supply local values field by field. A shared `style-policy: require` locks the shared style and policy, so surface any conflicting local values. `table-style` accepts `tidyverse`, `base`, `data.table` and `neutral`. `style-policy` defaults to `prefer` when absent. Use `require` with `tidyverse`, `base` or `data.table`. The following block prefers base R in new table work.

````markdown
```research-settings-v1
table-style: base
style-policy: prefer
```
````

When using the tidyverse idiom, apply its available readers and direct verbs coherently across import, transformation and any requested export.

| Analytical intent | Tidyverse-preferred starting point |
| --- | --- |
| Create a small table | `tibble::tibble()` or `tibble()` when attached. Use `data.frame()` if an API requires its precise behavior. |
| Read a CSV | `readr::read_csv()` if used occasionally; `library(readr)` and `read_csv()` if frequent |
| Export a requested CSV | `readr::write_csv()` or `write_csv()` when readr is attached |
| Transform the same set of columns | `mutate(across(...))` when semantics are genuinely uniform |
| Uniform repeated work over a collection | `purrr::map()` / `map2()` / `imap()` as fits the inputs; `walk()` for side effects |
| Ordinary data selection, joins and reshaping | Direct verbs from `dplyr` / `tidyr` in the project’s idiom |

Keep independently designed models and editable plots local to each analytical decision. Use native numerical functions such as `rowSums()` and `weighted.mean()` and keep explicit loops when requested or needed for state or early exit. Use supported APIs directly and explain material exceptions to the chosen table idiom.

When validation and tabulation share a category set, define it once and reuse it for membership and zero counts. Keep submission-level flags separate from the rule selecting people for analysis. To check editability on a copy, add one allowed category and verify the counts, including empty cells, and all unaffected denominators.

For standalone scripts, look for Air on the command path or in the active editor. Verify the executable with `--version`. [Air preserves deliberate breaks](https://posit-dev.github.io/air/formatter.html#persistent-line-breaks) in common calls. Use 80 columns as a guide. Split distinct conditions and assignments across lines, keeping simple calls like `filter(n > 1)` together. For layout-only edits compare parsed expressions. In documents, format temporary copies of R bodies and preserve fences, labels, options and prose.

`read.csv()` and `readr::read_csv()` can produce different classes, inferred types, column names and missing-value behavior; a style request does **not** establish that an existing import is equivalent after replacement. Verify affected inputs/results or preserve the existing call when equivalence is uncertain.

## Packages and Namespace Style

In a standard analysis session write `lm(mpg ~ wt, data = mtcars)` and `confint(fit)` directly. After `library(readr)`, write `read_csv(path)`. Keep a qualifier only where plain lookup would resolve incorrectly or fail. Choose `library()` versus `pkg::fun()` for add-on packages from **actual package use**: attach packages used widely with **one explicit `library(package)` call per line**; keep one-off functions qualified instead of loading an entire package. Do not generate package lists plus loops over `library()`/`require()` or insert `requireNamespace()` checks before every attachment. For already attached packages, prefer unqualified calls **only after confirming no package masks the intended function**. This is a heuristic, not a fixed threshold of exactly two calls.

```r
library(dplyr)

dat <- readxl::read_excel("input.xlsx")
dat |>
  summarise(mean_score = mean(score), n = n(), .by = group)
```

The example assumes complete scores and a dplyr version supporting `.by`.

A project may use `MASS` and `dplyr` extensively and want `select()` to mean **dplyr** without repeated `dplyr::` prefixes. In that case, **select a deliberate conflict-resolution policy**, not merely a different package load order. Base R's `library(MASS, exclude = "select")` and `conflictRules("MASS", exclude = "select")` are available without a new dependency. `MASS::select()` remains available; other non-conflicting `MASS` functions stay usable after attachment. Do not use `conflictRules()` after attachment and expect it to repair the already attached environment.

**Before changing an existing namespace or load order, read [package-conflicts.md](package-conflicts.md)** for options, when each is appropriate, and how to test function resolution. Preserve an intentional `dplyr::select` if you cannot establish the active conflict policy. Do not attach `readxl` or introduce `{conflicted}` automatically for one-off calls.

The choice between base R, tidyverse, `data.table`, and a mix is a **separate axis** from research-first organization. Do not mistake piping syntax for either interactivity or pipeline architecture.

## Modes and Authoring Surfaces

| Situation | Sensible default |
| --- | --- |
| Iterative research/exploration | Local models, editable arguments, transparent objects, short feedback loops |
| Reproducible research handoff | Identify inputs and non-obvious dependencies, preserve local editability and set a seed for stochastic work |
| Scheduled/production workflow | Favor tested interfaces, repeatability, and guarded automation where justified by the task |

For `.R`, use existing editor-compatible section markers (`# Model 1 ----`, for example). Use `# %%` only if the workspace already adopts it or the editor requires it. For `.Rmd`/`.qmd`, keep R calculations adjacent to their narrative **without changing frontmatter, prose, labels, chunk options, visibility, or cross-references incidentally**. Preserve existing named result chunks and add or move fit code within/near them in source order. If moving code from a hidden setup chunk would alter output visibility, choose an approach that keeps output behavior or explain the trade-off; formatting/rendering decisions belong to the relevant publishing skill.

A numbered sequence usually explains itself. Omit run instructions and descriptions of session mechanics. Explain a dependency only when the reader could reasonably miss it, such as a choice awaiting review. Explain the decision and point to the result object a researcher should inspect after an edit. Show that object or its native summary. Keep changing estimates, sample counts and conclusions in the response or a report generated from current objects. Fixed design values and prespecified thresholds belong beside the calculation.

Use narrative banners, custom output formatting and exports when requested. Preserve meaningful diagnostics. While approval is pending, leave independent analysis active and mark the affected step for review. Run clean-session QA separately with the documented inputs and order.

## Review Questions

- Can the researcher find and change a particular model's formula/estimator without opening another helper?
- Does a model's specification **and** calculation appear where its results are being evaluated?
- Can each important figure be customized where it is defined?
- Are repeated blocks genuinely independent, and are intentional differences preserved?
- Is any proposed abstraction stable enough to offset the cost of obscuring original function arguments?
- What question does each displayed result answer? Would another display repeat it?
- Which new objects have a reuse or inspection purpose? Which exist only to print a value?
- Does the analysis still run in the necessary order, not only in an already-populated interactive session?
- Have original output fields, statistical meanings, Quarto/Rmd identifiers, and package function resolution remained intact?
