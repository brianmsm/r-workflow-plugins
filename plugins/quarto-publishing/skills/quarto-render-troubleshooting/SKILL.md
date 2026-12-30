---
name: quarto-render-troubleshooting
description: Diagnose Quarto render failures or verify rendered websites, HTML, DOCX, PDF or slides. Check execution, dependencies, links, assets, citations, layout, browser interactions and offline delivery. Distinguish source, rendered, structural, visual and interactive evidence. Use static review when execution is forbidden, unsafe or unavailable. Excludes ordinary authoring, planned format/project design, report structure and cache strategy.
---

# Quarto Render Troubleshooting

Start with the first failing stage and the actual engine. For an execution halt check [object availability and working directory](references/render-troubleshooting.md#execution-errors-and-working-directory). For a completed render with a layout defect, inspect the [delivered artifact](references/render-troubleshooting.md#post-render-verification). If only CI fails, compare [execution environments](references/render-troubleshooting.md#local-vs-ci-differences).

## Preferred Workflow

1. Inspect the exact user-requested operation, QMD, output format, profile and relevant error/claim.
2. **Before running Quarto**, check whether the render would execute source code or other side effects, including pre/post-render scripts in the active project and profile. A rendering/verification request permits only its authorized, trusted scope; do not execute untrusted or unapproved computation to test a visual fix. If execution is forbidden, unsafe or unavailable, stay with source/static review and state the limit.
3. Prefer the smallest authorized render or output inspection that can answer the question. Use `quarto check` for engine problems and escalate to logs, `--debug` or `--execute-debug` only when the initial error is insufficient; exact commands are in the reference.
4. Fix the smallest relevant cause, then repeat only the affected verification under the same permission boundary.
5. Report source, render, structural, visual and interactive outcomes **separately**, including what was not checked.

## Rendered Artifact Verification

When the output exists but correctness matters, verify only the relevant artifact surface:

- HTML: open the generated file or served page; inspect visual layout, assets, links, anchors, navigation, figures, tables, collapsed sections, and screenshots when needed. Test configured interactions such as lightboxes in the browser. Before distribution, [check all embedded data](references/render-troubleshooting.md#html-verification), including hidden columns, against what the audience may receive. For [table controls and downloads](references/render-troubleshooting.md#table-controls-and-downloads), compare the data delivered with the scope each control promises.
- For a [website or interactive report](references/render-troubleshooting.md#websites-and-interactive-reports), follow a reader's route in the promised medium. Check a nested page when paths vary. If a reader can filter a view, compare the selection with the displayed content after changes or a return visit. A successful preview over HTTP leaves opening an extracted ZIP directly untested.
- For local HTML structure, run `python3 <skill-dir>/scripts/check_html_artifact.py <output.html>`. Add [`--bundle-root DIR`](references/render-troubleshooting.md#local-html-structure) before the path to check links to files delivered together on disk. Inspect escaped-markup candidates in context. A successful render can display a component's source. The helper cannot test the browser experience.
- DOCX: check text, XML, citations, captions, figures and sections. For layout, [inspect visible content across page breaks](references/render-troubleshooting.md#docx-verification) in the target application or name the substitute. Verify application-specific issues in the affected reader when available.
- PDF: inspect produced pages, figure/table placement, pagination, references, and any LaTeX or Typst-specific visual issue.
- Citations and references: check for raw citation keys, bibliography heading language, CSL/citeproc behavior, DOI/link output, and rendered reference formatting when relevant.
- Post-render scripts: confirm the script ran on the intended artifact, did not affect other formats, and produced the expected bounded transformation.

Always state which formats were rendered and which artifacts were inspected.

Keep verification levels distinct:

1. Source/static: source, paths, configuration, and references were inspected without rendering.
2. Rendered: the requested command completed and produced the expected artifact.
3. Structural: relevant DOM, anchors, resources, or package structure were inspected.
4. Visual: the artifact was opened or captured and relevant pages, sections, figures, tables, and rendered diagrams were reviewed at appropriate viewports or zoom levels.
5. Interactive: configured controls such as links, navigation, collapsed sections, or lightbox were exercised.

Do not combine these levels into a single pass claim. If a required level cannot be checked, report it as unverified.

## No Render Requested Or Unavailable

If the user explicitly says not to render, says they will render themselves, or render tools are unavailable, perform source/static checks only. Do not invoke render commands, do not imply layout verification, and state that rendered outputs were not verified.

## Common Fix Areas

Diagnose the specific failing layer rather than running a universal checklist:

- **Source/configuration:** YAML placement, profile, engine and document-versus-project metadata.
- **Execution/inputs:** cell and package errors, working-directory/paths, input assets, bibliography/CSL and generated files; inspect `.libPaths()` or runtime versions only when an observed environment failure requires it.
- **Output engines:** LaTeX/Typst PDF, DOCX sections/tables/captions, presentation navigation, HTML themes and assets.
- **Rendered fidelity:** anchor targets, citations, Mermaid SVG, lightbox and readable labels/contrast at actual display widths; verify configured browser interactions when warranted.

Do not create environment checks, caches or wrappers inside the user's QMD as a default response to troubleshooting.

## Boundary Rules

Use other skills when the main task is not troubleshooting:

- `quarto-authoring-core`: writing or reviewing ordinary `.qmd` content.
- `quarto-project-configuration`: designing `_quarto.yml`, `_metadata.yml`, profiles, render targets, or project structure.
- `quarto-format-configuration`: choosing or configuring output formats before a failure occurs.
- `quarto-computation-performance`: reducing expensive recomputation, cache/freeze strategy, precomputed artifacts, or pipeline escalation.
- `quarto-report-design`: report structure, audience, and communication design.

Hosting/CI deployment and comprehensive accessibility audits are outside the currently implemented skills; do not route work to nonexistent skills.

## Verification Discipline

Use **"verified" only for actions performed**. A successful `quarto render` does not establish readable figures, resolved links or working interactive controls. Distinguish source/static, rendered, structural, visual and interactive evidence; explicitly name any untested format or medium rather than implying it passed.

For other failure signatures, use the [diagnostic index](references/render-troubleshooting.md#contents).
