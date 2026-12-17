# Repository Roadmap

This is the **global plugin map and development horizon**, not a release schedule and not the implementation plan for any individual plugin. The [root architecture](architecture.md) defines shared design rules. Each implemented plugin may maintain its own `docs/architecture.md` and `docs/roadmap.md` for domain-specific scope and staged work.

## Source map

The twelve plugins contain 34 skills in source. The catalog versions below contain 32. Study setup and Quarto report setup are pending release. See each linked README for scope and the changelog for changes by release.

| Plugin | Scope | Skills | Catalog version |
| --- | --- | ---: | --- |
| [`r-analytic-core`](../plugins/r-analytic-core/) | Interactive research and teaching code, review and verification | 1 | 0.2.0 |
| [`r-data-wrangling`](../plugins/r-data-wrangling/) | Import, types, audit, transformations and integration | 3 | 0.2.0 |
| [`r-applied-analysis`](../plugins/r-applied-analysis/) | Descriptives, categorical and continuous regression, survey, missing data and mixed models | 5 | 0.2.0 |
| [`r-psychometrics`](../plugins/r-psychometrics/) | Items, reliability, EFA, CFA/SEM, group invariance and unidimensional IRT | 5 | 0.3.0 |
| [`r-simulation-methods`](../plugins/r-simulation-methods/) | Synthetic data, power, precision, study design and Monte Carlo execution | 4 | 0.2.0 |
| [`r-research-projects`](../plugins/r-research-projects/) | Optional setup, analysis planning and reproducible project handoff | 3 | 0.1.0 |
| [`r-research-outputs`](../plugins/r-research-outputs/) | Statistical figures and tables for requested deliverables | 2 | 0.1.0 |
| [`r-meta-analysis`](../plugins/r-meta-analysis/) | Independent and nested study effects | 1 | 0.1.0 |
| [`r-package-development`](../plugins/r-package-development/) | Package engineering, checks and release preparation | 1 | 0.1.0 |
| [`rmarkdown-workflows`](../plugins/rmarkdown-workflows/) | Classic R Markdown maintenance and rendering | 1 | 0.1.0 |
| [`quarto-publishing`](../plugins/quarto-publishing/) | Report setup, authoring, design, configuration, computation and render checks | 7 | 0.2.8 |
| [`quarto-bento`](../plugins/quarto-bento/) | Bento application workflow, composition and recovery | 1 | 0.2.3 |

### Cross-Plugin Boundaries

- `r-analytic-core` is **optional transversal guidance**, not a required dependency of every plugin and not a substitute for specialized statistical judgment.
- `r-data-wrangling` owns preservation and transformation of data meanings, keys and observation units. It does not choose imputations, score validity, design-based variances or statistical estimators.
- `r-applied-analysis` handles general analyses; `r-psychometrics` handles measurement-specific methods. Statistical overlap is resolved by the **primary user task**, not by duplicating whole skills.
- `r-simulation-methods` owns replication designs and evaluation machinery even when a simulation studies psychometric estimators; the psychometrics plugin can supply domain assumptions or model interpretation.
- `r-package-development` concerns building software packages; analysis or publishing plugins may help with examples and documentation but should not own package engineering.
- `quarto-bento` owns the Bento application state/identity/operation contracts, not generic Quarto authoring, narrative or performance. Its skill may consult available companions by capability; it does not depend on their installation paths or require all of them.
- `quarto-publishing` is Quarto-first even for Python/Julia/prose projects. `rmarkdown-workflows` is for classic R Markdown; full migrations into Quarto should use the Quarto migration capability when implemented.

## Next Development Decisions

1. **Keep documentation and releases aligned:** distinguish planned, implemented, tested, and published behavior. Maintain a canonical map here rather than repeating a detailed roadmap in each conversation.
2. **Continue evidence-based Quarto refinement:** use its internal roadmap and real project testing to decide whether to split deferred skills such as multiformat compatibility, R Markdown migration, deployment, and accessibility.
3. **Validate transfer before release.** Test fresh research prompts and counterexamples. Use the [integration evidence](candidate-validation.md) to identify untested cases.
4. **Test portability where useful:** retain common `SKILL.md` content and add only proven adapters for agent runtimes. Separate standalone skill compatibility from full native plugin installation.
5. **Keep releases independent:** the next plugin may start at `0.1.0` without changing `quarto-publishing` or the rest of the monorepo.

## Implementation Gate for a New Plugin

Before creating a plugin folder or a list of skills, establish: its primary user tasks; clear in/out scope and handoffs; overlap with the existing catalog; an initial small set of reusable skills with unambiguous triggers; and a minimal test plan. Keep speculative skills as a map, not placeholder directories. Prioritize improvements observed in real tasks over feature-count targets.

The [original EPIC](research-methods-epic-01.md) and [integration evidence](research-methods-integration-evidence.md) record earlier scope. Prioritize externally justified extensions such as longitudinal measurement, advanced sampling or synthesis, and uncertainty for more complex models only with suitable example data and validation.
