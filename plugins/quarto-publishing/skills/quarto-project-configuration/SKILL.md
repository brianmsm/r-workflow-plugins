---
name: quarto-project-configuration
description: Use when designing or reviewing shared Quarto project configuration, including _quarto.yml, _metadata.yml, shared metadata, project profiles, parameters, render targets, project types, engine-aware execution settings, and document-vs-project YAML placement. Do not use for single-document authoring, format-specific output styling, deployment, CI, custom extensions, performance architecture, or deep render troubleshooting.
---

# Quarto Project Configuration

## Choose the scope

For help choosing how to set up a new report, start with `quarto-report-init` when available before creating files. A standalone report may need only document YAML. For shared behavior, match the `project:` block in `_quarto.yml` to the intended type (`default`, `website`, `book` or `manuscript`, for example).

Place each default where it benefits the intended documents. Centralize repeated YAML only when it simplifies maintenance. Prefer a small reversible change and explain which documents inherit it.

| Applies to | Put it in | Example |
| --- | --- | --- |
| Whole project | `_quarto.yml` | Shared bibliography, CSL, language, citation or cross-reference defaults |
| One directory | Its `_metadata.yml` | A table of contents for reports only |
| One document | Its `.qmd` YAML | An intentional exception for a summary |

Document settings take precedence over directory defaults, then project defaults. Check intentional overrides when moving a setting. For a document that declares `format`, specify its complete intended list of formats. See the [metadata examples](references/quarto-project-configuration.md) when combining layers.

## Identify what varies

- **Report inputs.** Use explicit, stable [parameters](references/quarto-project-configuration.md) for values such as region or year. Keep unrelated documents independent of those values.
- **Build configuration.** Prefer a local option or one-time render argument when sufficient. Use clearly named profiles for recurring alternatives such as development and production. Put needed metadata directly in the profile because Quarto does not resolve `metadata-files` there.

## Check what the build selects and copies

Keep `project.render` predictable as files change. In a project review or profile change, trace active `project.pre-render` and `project.post-render` commands, including their inputs and outputs. Check `output-dir`, copied resources and ignored files against the repository layout.

**Before sharing a profile build**, check the [selected inputs](references/quarto-project-configuration.md#check-the-selected-inputs). A shorter profile list can retain base targets. On a trusted project with permission to inspect, run `quarto inspect --profile public` from the root, substituting the intended profile. Compare `files.input` and `files.resources` with the approved documents and assets, respectively. Check the default separately if it must remain unchanged.

For audience-specific builds, also check [resources](references/quarto-project-configuration.md#resources) and files left in the output directory from earlier builds. Excluding an internal document from rendering can still leave its old HTML available. If inspection is unavailable or forbidden, identify what remains unverified from YAML alone.

## Review shared execution settings

Check the actual sources (`.qmd`, notebooks and scripts) and engines (knitr, Jupyter or Julia) before recommending execution, cache or environment changes. Check how `execute-dir` affects relative paths and how shared `execute` settings affect collaborators. Use the [project freeze example](references/quarto-project-configuration.md) when considering reuse of earlier results.

## Keep the review at project level

Review where format settings belong. Leave styling, templates and output behavior to `quarto-format-configuration`, computation and cache design to `quarto-computation-performance`, and failure diagnosis to `quarto-render-troubleshooting`. Limit prose and syntax discussion to explaining placement. Identify dependencies on extensions, filters, branding, project templates, scripts, assets or validators without implementing them. Leave hosting, deployment and CI pipelines outside the review.
