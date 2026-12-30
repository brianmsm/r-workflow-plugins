# Changelog

All notable changes to `quarto-publishing` will be documented here.

## [Unreleased]

## [0.4.0] - 2026-12-30

### Added

- Guide Website navigation, links across pages, shared content and the choice between native features and custom build steps.
- Cover HTML components, JavaScript includes, theme customization and resource loading for websites and standalone reports.
- Add an optional `--bundle-root DIR` to the HTML checker for links to pages and downloads delivered together on disk.

### Changed

- Check interactive results across filtering and return navigation. Distinguish served pages, extracted sites and isolated HTML files when verifying delivery.

### Fixed

- Ignore surrounding whitespace in local fragment links and keep the HTML checker's JSON readable with non-ASCII paths and legacy filename encodings.

### Validation

- Passed 20 HTML checker tests and rendered the documented navigation, script and theme examples in a two-page site with Quarto 1.11.10.
- Tested synthetic examples on Linux over HTTP and from an extracted ZIP without network access, including return navigation and independent controls on the same page.

## [0.3.1] - 2026-12-22

### Added

- Apply an explicitly requested style skill alongside the report's reader profile. Save its name and scope only when the user requests reuse.

### Changed

- Verify the promised scope and content of table filters, clipboard copies and downloads, including off-page rows, embedded records and hidden workbook sheets. Distinguish simulated clipboard checks from actual transfers.

## [0.3.0] - 2026-12-17

### Added

- Add `quarto-report-init` for guided report setup and explicit changes to editorial preferences. Reuse an existing brief and keep one-off decisions local to the report.

### Changed

- Keep the academic or technical structure of mixed reports and use executive guidance to clarify decisions, evidence and limitations.
- Check visible DOCX content across page breaks and distinguish clipping and unintended gaps from intentional pagination.
- Trace rendered model comparisons back to the same evidence used for narrative and displays.

## [0.2.8] - 2026-12-14

### Changed

- Organize report design around reader tasks and distinguish folded HTML source from hidden code. Preserve other output formats when applying document settings.
- Clarify how profile-specific resource lists affect the files copied to a public build. Test the public profile with a disposable project.
- Clarify project script execution even when document computation is disabled.
- Route requested R figures and tables to optional specialist guidance while retaining report design.

## [0.2.7] - 2026-12-12

- Show a computed Quarto table with a direct summary and caption. Distinguish an in-cell model inspection from precomputation for a separate report render.

## [0.2.6] - 2026-11-29

- Made the figure and cross-reference examples runnable with the monthly airline passenger series included with R, and identified the input to the table display cell.

## [0.2.5] - 2026-11-28

### Changed
- Extended teaching design across native and Quarto formats, with learner-order review, continuity with reference materials and preservation of editable decks.

### Added
- Included the MIT license and copyright notice in the standalone plugin.

### Fixed
- Route Reveal.js slide links to interactive verification to avoid false broken-anchor errors in the HTML checker.

## [0.2.4] - 2026-11-21

### Added
- Defined teaching and slide-design behavioral scenarios, including visual balance and numeric consistency; independent behavior testing remains pending.

### Changed
- Improved case-based learning progression, evidence provenance, parameter interpretation, and coordination of slides, code, notes and handouts.
- Added method-focused versus application-focused scientific talk guidance with audience- and time-proportionate depth and nominal descriptive titles.
- Strengthened projected slide design: readable type, balanced use of space, multi-slide blocks, selective takeaways, notes for oral explanation, and consistent numeric notation.
- Clarified Reveal.js/Bento ownership, discouraged habitual use of smaller text, and strengthened checks of diagrams and published-versus-reproduced examples.
- Refined skill descriptions and routed references without adding mandatory slide quotas or new workflows.

### Verification
- All six skill entrypoints passed structural validation; affected Markdown rendered. Prospective agent-behavior cases are not yet executed.

## [0.2.3] - 2026-10-26

### Added

- Added on-demand pedagogical communication guidance covering learner outcomes, controlled comparisons, derivations, evidence levels and progressive explanations without binding pedagogy to a presentation engine.

### Changed

- Prefer concise nominal slide titles, aligned successive states and explanation-driven slide transitions, including Reveal.js-only `auto-animate` usage in the format reference.
- Clarified optional cooperation with `quarto-bento-workflow`: keep teaching and slide-design decisions format-independent, choose implementation by output engine, and disclose animation-fidelity limits when migrating Reveal.js QMD to Bento.

## [0.2.2] - 2026-09-10

### Changed

- Refined presentation guidance from a report's successive reader corrections: selective linked reading guides, shared-origin method explanations, distinct diagnostic/association/fit claims, and explicit references, directions, and neutral values for contrasts and transformed metrics.
- Added comparison-table patterns for grouped headers, statistic scales, reference categories, unavailable estimates, consistent typography, and usable narrow-screen lookup without hiding central evidence.
- Added guidance for supported Mermaid color controls, responsive composition, and browser verification of displayed text, contrast, image alternatives, table access, settled widgets, and real keyboard operation. Lightbox remains supplementary to readable inline figures.

## [0.2.1] - 2026-09-08

### Changed

- Hardened short-request report design with conditional analysis-scope maps, preserved observational units, attributed decision requirements, incomplete-data denominators, consistent reader/technical labels, transformed-scale provenance, and coherent visual sequences.
- Added explicit raw-HTML authoring guidance and paired color/displayed-size checks after field trials exposed escaped summary cards and low-contrast title text.
- Added a bounded, read-only HTML integrity helper with regression tests; markup in code remains an advisory requiring context, and structural results do not imply visual or interactive verification.
- Clarified `quarto-report-design` activation and workflow for public and institutional executive-academic reports, including communication briefs, public-versus-internal terminology, point-of-need definitions, evidence routes, final-product voice, and non-invention of unestimated views.
- Added visual-narrative guidance that distinguishes observed, transformed, diagnostic, didactic, and process artifacts and keeps captions, alt text, labels, and report prose aligned.
- Made lightbox the preferred default for HTML executive and executive-academic reports with figures that benefit from close inspection, while preserving readable base presentation.
- Separated source, render, structural, visual, and interactive verification claims and strengthened checks for Mermaid, collapsible content, rendered terminology, and lightbox behavior.
- Recorded anonymized pilot findings supporting calibration of the existing skills rather than creation of a new report skill.
- Clarified that evidence-backed, verified derivations within the authorized analytical scope are allowed, while unsupported aggregates and new analyses introduced solely for narrative symmetry remain excluded.

## [0.2.0] - 2026-06-15

### Added

- Added practical Quarto presentation format guidance for revealjs, PowerPoint, and Beamer workflows.
- Added slide-deck design guidance for audience, purpose, message titles, narrative sequence, slide density, and report-to-slides conversion.
- Added presentation-output verification guidance for revealjs, PowerPoint, and Beamer artifacts.

### Changed

- Refined `quarto-authoring-core` handoffs so project-level configuration routes to `quarto-project-configuration` when `.qmd` authoring is no longer the main concern.
- Kept the router skill deferred pending further evidence, relying on existing skill handoffs for broad presentation workflow coverage.

## [0.1.1] - 2026-06-15

### Changed

- Clarified `quarto-report-design` guidance for mixed and technical reports so source code remains inspectable with folded code when appropriate, instead of being hidden by global `echo: false`.
- Calibrated handoff guidance among existing Phase 1 skills so `quarto-authoring-core` does not act as the default for every `.qmd` task.
- Strengthened `quarto-report-design` activation for manuscript/report restructuring, Results/Discussion boundaries, objectives/hypotheses, analytical narrative, and local review constraints.
- Strengthened DOCX and format-specific guidance for `reference-doc`, tables, captions, Word-oriented notation, CSL/citeproc behavior, and bounded post-render configuration.
- Strengthened `quarto-render-troubleshooting` guidance for rendered artifact verification across HTML, DOCX, PDF, citations, links, and post-render outputs.
- Strengthened `quarto-computation-performance` guidance for do-not-execute requests, expensive renders, external/generated artifacts, simulations/models, and proportional validation.

## [0.1.0] - 2026-05-02

### Added

- Added Claude Code plugin and marketplace metadata for `quarto-publishing`.
- Added agent setup documentation for Codex, Claude Code, and Gemini CLI installation paths.
- Added Codex interface branding with plugin icon and logo assets.
- Added the initial `quarto-authoring-core` skill for Quarto `.qmd` authoring and review across R/knitr, Python/Jupyter, Julia, and prose-only workflows, with light adaptation of R Markdown idioms inside `.qmd` files.
- Added compact `.qmd` authoring patterns for YAML, executable cells, cross-references, citations, callouts, and light R Markdown interoperability.
- Added the initial `quarto-project-configuration` skill for `_quarto.yml`, `_metadata.yml`, shared metadata, profiles, parameters, and project-level configuration review.
- Added compact Quarto project configuration patterns for metadata placement, project profiles, render targets, parameters, resources, and project-level `freeze`.
- Added the initial `quarto-format-configuration` skill for output-format YAML and format-specific rendering behavior.
- Added compact Quarto format configuration patterns for HTML, PDF via LaTeX, PDF via Typst, DOCX, presentations, secondary formats, and advanced output mechanisms.
- Added the initial `quarto-computation-performance` skill for expensive computation, long renders, cache/freeze strategy, externalized computation, precomputed artifacts, engine-aware execution behavior, and proportional validation.
- Added compact Quarto computation performance patterns for cache/freeze, artifacts, pipeline escalation, random seeds, and long-render validation.
- Added the initial `quarto-render-troubleshooting` skill for Quarto render failures, rendered-output defects, diagnostics, targeted fixes, and honest verification.
- Added compact Quarto render troubleshooting patterns for YAML, execution, paths/assets, LaTeX, Typst, citations, cross-references, HTML verification, and local-vs-CI differences.
- Added the initial `quarto-report-design` skill for executive, technical, academic, and mixed Quarto report structure.
- Added profile-specific report design references for executive, technical, and academic reports, plus a basic transitional accessibility checklist.

### Removed

- Removed the scaffold `quarto-publishing-workflow` skill because it was superseded by the six Phase 1 skills and created broad activation overlap.

## [0.0.0] - Scaffold

Scaffold version; not a public release.

- Added the initial plugin manifest.
- Added the initial `quarto-publishing-workflow` skill.
- Added local Codex marketplace metadata.
