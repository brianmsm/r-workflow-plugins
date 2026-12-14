# R Analytic Core Architecture

## Purpose and Scope

`r-analytic-core` defines **how an agent writes and edits analytical R code in research workflows**. It is about a researcher's ability to inspect, modify, and rerun specific choices, not about choosing statistical methods or optimizing an industrial pipeline. Treat a conventional analyst using R as a working research environment, not necessarily as a software-package developer.

The guiding principle is **analysis-first coding**: optimize for the next analytical decision and point-of-use edit. This includes the **locality of analysis**, deliberate rather than reflexively eliminated repetition, restrained helper functions, and tool-based verification that does not clutter the research code.

The style is a **context-sensitive default**, not a rule overriding explicit user requests or existing project conventions.

## Three Independent Dimensions

1. **Working mode:** interactive/exploratory analysis; reproducible analytical handoff; deliberately automated or production-oriented execution. These are not mandatory stages.
2. **R idiom:** tidyverse, base R, `data.table`, or an intentional combination. Default to tidyverse for new tabular work when suitable. Preserve an explicit preference for base R, `for` or a project idiom. A choice of R syntax does not determine the execution mode.
3. **Editing/execution surface:** `.R` scripts, R chunks in `.Rmd`, and R cells in `.qmd`; preserve current section/chunk conventions and the actual host's execution semantics.

Choose the table idiom in order of precedence. Follow explicit task choices within their scope, then required project style, then the idiom of existing files. For new work, apply the preferred project style, then established conventions, then the tidyverse default. Optional `RESEARCH.md` and `RESEARCH.local.md` settings work without any other plugin. Ask only when a genuine ambiguity changes scientific meaning or significant architecture.

## Behavior Boundaries

### In Scope

- Keep independently editable specifications, estimations, immediate diagnostics, and tailored figures near their section's analysis.
- Prefer visible native calls and intentional repetition where models or plots may diverge. Keep the fit and show the smallest set of existing displays that answers the research question. Name other objects for analysis, later use or independent inspection.
- Separate genuinely invariant extraction or recoding helpers from evolving modelling/visualization decisions.
- Use already attached packages coherently; choose attachment/qualification from actual use. When a frequently used package masks a frequently used function, prefer a clear, minimal conflict resolution at setup over repeated qualification, provided the effective binding is verified.
- Maintain inspectable dependency order and proportionate reproducibility without forcing a packaged workflow; do not move individual analytic decisions into a QMD setup mega-chunk.
- Default to simple, literal per-package `library()` statements and qualified occasional calls, not package auto-installation, environment/`renv` bootstrapping, working-directory detection or speculative `stopifnot()` checks. Preserve established project setup and target any genuinely silent data-loss risk only when warranted.
- Inspect data/session state directly where authorized, distinguish that from persistent source contracts, and preserve all original reported metrics when streamlining runtime guards.
- Preserve statistical and data-handling meaning when making code-only edits.

### Out of Scope

- **Applied analysis / psychometrics:** selecting models, estimators, diagnostic thresholds, and scientific interpretations. `r-analytic-core` preserves the user's decisions but does not replace domain expertise.
- **Simulation methods:** replication design, Monte Carlo operating characteristics, and automated condition grids. Iteration and functions may be essential there.
- **R package development:** public APIs, software engineering architecture, testing conventions and CRAN release practices, where abstraction is often beneficial.
- **Quarto/R Markdown publishing:** YAML, rendering, report design, citations, and output formatting. This plugin governs only the R code inside those documents.
- **Production data pipelines:** when the user's primary task is unattended automation, the host's pipeline requirements override research-first style defaults.

Plugins are independently usable; do not introduce hard dependency chains or clone content from other plugin skills.

## Current Skill and Resources

`r-analytic-coding-principles` is one general skill with meaningful conditional guidance:

- `SKILL.md` states the defaults, workflow, boundaries and when to load supporting references.
- `references/research-first-coding-style.md` holds practical worked examples and coding-mode rules.
- `references/verification-and-guardrails.md` holds targeted inspection, diagnostic output preservation, and verification practices.
- `references/package-conflicts.md` gives context-driven attachment/qualification decisions and tested base R options (`exclude`, `conflictRules`), with `{conflicted}` strictly optional.
- `references/classroom-r-scripts.md` specializes the general code style for scripts and Quarto notebook chunks students actually run.
- `scripts/review-script.R` checks standalone interactive scripts for review candidates without evaluating user code. Its tidyverse table finding follows the declared project style or the selected review mode. The agent resolves exceptions in context.
- `scripts/review-bindings.R` reproduces trusted literal package attachments in a fresh R process to check visible names against exports. It never runs the reviewed analysis or rewrites it.
- `agents/openai.yaml` supplies optional Codex UI metadata. It is not the portability contract.

No plugin router, test hooks, or assets are necessary at this stage. Agent-specific manifests are small distribution adapters. Source-based skill content must remain usable without an R-specific MCP server or Codex-only APIs.

### Conditional Future Skills (not implemented)

- `r-interactive-analysis-style`: only if live-session/editor interaction develops a distinct recurring workflow beyond the general coding principles.
- `r-proportional-defensive-coding`: only if repeated input-integrity and check-placement requests justify separate activation.
- `r-analysis-refactoring-boundaries`: only if real edits repeatedly change analytical semantics despite the core skill's guidance.
- `r-analytical-reproducibility`: only if a sustained workflow around clean-session reproduction, file artifacts, and environments warrants its own scope.

These are **candidate capabilities**, not a promised skill count. When splitting a topic, transfer its detailed content rather than duplicating it and revise descriptions/handoffs.

## Design Trade-offs

- Intentional code duplication may cause drift. Validate named shared assumptions and user-intended differences **without imposing a loop**.
- An ordinary interactive analysis targets the current data. Verify calls and results externally. Keep automatic rejection or recovery only when required by the assignment or an established workflow.
- Functions are acceptable for stable, obvious mechanics; avoid wrappers that obscure the original estimator or graphic choices. Keep each independently revised CFA formula/string beside its `cfa()` fit and relevant outputs.
- A reproducible full run can coexist with local editing. Do not promise clean-session reproducibility based only on objects that happen to exist interactively.
- Code-only changes in `.qmd`/`.Rmd` preserve frontmatter, chunk labels/options, output behavior, and prose. The document-owning plugin handles any deliberate publication changes.
- Prefer the configured formatter or available Air for new standalone scripts. Hand formatting is sufficient without a tool. No formatter installation, `renv`, dependency preflight, `stopifnot()` scaffold, CI, or hook is required by this plugin. Inspect silent semantic risks in R and resolve them on the supplied data. Preserve required methodological constraints.

## Growth and Verification

Follow [the plugin roadmap](roadmap.md) and [validation scenarios](validation-cases.md). Test future skill changes through fresh realistic tasks, compare outcomes rather than phrasing, track actual R semantics, and record observed failures before modifying scope. The first release passed the scoped behavioral gate; later releases require their own proportionate validation and a separate marketplace publication step.
