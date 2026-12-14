---
name: quarto-computation-performance
description: Use when Quarto execution cost, safety or recomputation governs decisions about calculations in QMD versus scripts, cache/freeze, external artifacts, model or simulation runs, random seeds and pipelines. Respect no-execution constraints and validate proportionally. Not for ordinary QMD syntax, output styling, project configuration, report design, or render-error diagnosis.
---

# Quarto Computation Performance

## Core Judgment

Decide whether the `.qmd` should compute results directly, consume precomputed artifacts, or sit downstream from an external pipeline.

A `.qmd` may contain lightweight, transparent computation. Heavy simulations, expensive model fitting, large preprocessing steps, or repeated report generation should usually be externalized or cached deliberately.

## Decision Sequence

1. Identify the expensive parts: data import, preprocessing, model fitting, simulation, figure/table generation, repeated renders, or multi-document project rendering.
2. Decide the appropriate execution strategy: ordinary execution for cheap computations, document/project-level `execute: cache`, cell-level `cache: true`, document/project-level `execute: freeze`, precomputed artifacts, external scripts, or a pipeline tool.
3. Preserve reproducibility by keeping source code for generated artifacts, recording random seeds for stochastic results, avoiding hidden manual artifacts, and ensuring outputs can be regenerated.
4. Validate proportionally by inspecting code/YAML first, rendering the smallest relevant target, and refreshing cache only when invalidation is uncertain.
5. State verification honestly: do not claim a full render, cache refresh, or artifact regeneration unless it actually ran.

## Non-Execution And External Artifacts

- If the user says not to execute or render, use static checks only: inspect source, chunk labels, object names, paths, artifact references, and diffs.
- For Quarto documents that consume generated tables, figures, model summaries, or simulation outputs, inspect the generating script and the mapping between labels, filters, model variants, captions, and narrative claims before changing prose.
- Regenerate only the affected artifact when possible, and avoid full simulation/model reruns when targeted validation answers the risk.
- Distinguish "artifact exists" from "artifact is correct and aligned with the report prose."

## Quarto Mechanisms

- Use document/project-level `execute: cache` or cell-level `cache: true` for reusable execution results, but check the execution engine before assuming cache behavior.
- Use document/project-level `execute: freeze` mainly for global project renders; do not present `freeze` as chunk-level cache.
- Remember that incremental renders of a single document or subdirectory execute code by default, even in projects that use `freeze`.
- Treat R/knitr, Python/Jupyter, and Julia execution as engine-specific when cache, environments, kernels, or invalidation are part of the task.
- `--no-execute` suppresses document computation. Configured [project scripts](https://quarto.org/docs/projects/scripts.html) can still run. Inspect the active profile and pre/post-render commands before a render. If execution is forbidden, review source or existing output only.
- Use render flags such as `--cache`, `--no-cache`, `--cache-refresh`, `--execute`, `--no-execute`, `--execute-param`, `--execute-params`, `--execute-dir`, `--use-freezer`, and `--profile` only when they support targeted validation or a clear workflow.
- Treat `targets`, `drake`, Make, Arrow, DuckDB, Parquet, `.rds`, `.qs`, and similar tools as workflow choices, not default requirements.

## Boundaries

Use `quarto-project-configuration` for general `_quarto.yml`, profiles, parameters, render targets, output directories, and project structure.

Use `quarto-authoring-core` for ordinary cell options, inline computations, figures, tables, citations, cross-references, and `.qmd` structure.

Use `quarto-format-configuration` for output-format YAML, styling, templates, PDF/Typst/DOCX/revealjs/PowerPoint behavior, and format-specific rendering behavior.

Use `quarto-render-troubleshooting` for failed renders, logs, LaTeX/Typst errors, missing files, broken links, or output inspection unless the core issue is long-running recomputation.

CI, hosting, and release automation are outside the current skill's scope; do not invoke an unimplemented deployment skill.

## References

Check the [engine](references/computation-performance.md#engine-aware-execution) before changing caching. For stale output, trace the relevant [cache](references/computation-performance.md#cache-basics), [project freeze](references/computation-performance.md#freeze-basics) or [artifact provenance](references/computation-performance.md#precomputed-artifacts). For stochastic work, verify [seeds](references/computation-performance.md#random-seeds).
