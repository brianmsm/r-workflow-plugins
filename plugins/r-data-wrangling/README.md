# R Data Wrangling

Prepare research tables while keeping identifiers, variable meanings, missingness and units of observation explicit. This plugin provides editable R procedures, not an R package or pipeline framework.

**Latest release: 0.2.0.** The [changelog](CHANGELOG.md) distinguishes working-tree additions from that release. Independently versioned as `r-data-wrangling-v0.2.0`, with Codex, Claude Code and Antigravity CLI adapters. Native discovery and sampled behavior are documented in the [release evidence](https://github.com/brianmsm/r-workflow-plugins/blob/r-data-wrangling-v0.1.0/docs/research-methods-release-evidence.md); this is not a guarantee that arbitrary generated code is correct.

## Implemented Skills

| Skill | Primary task |
| --- | --- |
| [r-data-import-and-types](skills/r-data-import-and-types/SKILL.md) | Import delimited, Excel and statistical files and inspect Parquet datasets. Preserve identifiers, labels and missing meanings; choose deliberate analysis types and export metadata. |
| [r-data-transform-and-integrate](skills/r-data-transform-and-integrate/SKILL.md) | Apply declared recodes, equality joins, schema-aware stacking, long/wide transformations and deterministic grouped aggregation. |
| [r-data-quality-audit](skills/r-data-quality-audit/SKILL.md) | Review keys, eligibility, codebook violations and response patterns before deciding on corrections. |

Use the skill by name or describe the data task. Natural-language selection remains host-dependent. Each skill routes to details only when the operation requires them.

## Scope

Use the project's R style for in-memory tables. The [execution guide](skills/r-data-transform-and-integrate/references/table-execution.md) covers base R, dplyr and data.table, plus bounded operations on Arrow Datasets and DuckDB. Table syntax and where a query runs are separate choices. Select packages for the task. No package bundle or project configuration is required.

The procedures retain imported inputs, explicit code mappings, inspection tables and researcher-editable native calls. They distinguish incomplete labels, SPSS user missings, tagged missing values, meaningful duplicate records, unmatched keys, recorded versus absent occasions, and all-missing aggregation.

The optional `r-analytic-coding-principles` capability supplies general research coding conventions. No sibling plugin, private source, fixed installation path or particular MCP server is required.

## Boundaries

- This plugin implements a supplied scoring/aggregation rule; psychometrics owns the rule's measurement validity.
- It preserves and describes missingness; applied analysis owns imputation, likelihood-based treatment and inferential assumptions.
- It can prepare known design variables and descriptive weighted inputs; applied analysis owns survey design, variances and uncertainty.
- It changes table structure; it does not select regression, longitudinal or latent models. Publishing belongs to the relevant authoring workflow.
- The lazy examples cover selected operations. They do not establish throughput, memory limits or portability to arbitrary SQL dialects. Fuzzy, rolling and interval joins, production orchestration and project scaffolding remain outside scope.

Delimited import, synthetic Excel/SPSS round-trips, labelled/tagged vectors, recoding, equality joins, stacking, pivots and aggregation have targeted numerical evidence. SAS/Stata file round-trips, every spreadsheet date system, timezone-sensitive exports and arbitrary custom classes are not certified. See [validation and handoff](docs/validation.md) for tested versions, actual results and behavioral limits.

## Reproduce the Numerical Checks

From the repository root, with the listed test packages already available:

```bash
Rscript --vanilla plugins/r-data-wrangling/tests/synthetic-cases.R
```

For the survey audit, run `Rscript --vanilla plugins/r-data-wrangling/tests/audit.R`. In a repository checkout, `Rscript --vanilla tests/data-engines.R` checks the execution examples with dplyr, data.table, Arrow, DBI, dbplyr and DuckDB. These checks cover synthetic semantics, not performance at scale.

The import script creates only synthetic in-memory inputs and temporary round-trip files. Its assertions and expected-error handling are test infrastructure, not boilerplate to inject into research scripts. It installs nothing and does not execute existing user analyses. `writexl` is used only to construct a small Excel test fixture; it is not a plugin runtime dependency.

The three host adapters preserve the same shared skill bodies. JSON/skill validation, native loading and statistical correctness remain separate evidence levels.

## Installation

From the registered `r-workflow-plugins` marketplace:

```sh
codex plugin add r-data-wrangling@r-workflow-plugins
claude plugin install --scope user r-data-wrangling@r-workflow-plugins
```

Install with Antigravity CLI from the tagged directory. See [agent setup](https://github.com/brianmsm/r-workflow-plugins/blob/main/docs/agent-setup.md#antigravity-cli) for updates and verification.

```sh
agy plugin install https://github.com/brianmsm/r-workflow-plugins/tree/r-data-wrangling-v0.2.0/plugins/r-data-wrangling
```
