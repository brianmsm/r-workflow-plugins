# Changelog

All notable changes to `r-analytic-core` will be documented here. Versions and tags are independent of other plugins.

## [Unreleased]

## [0.3.0] - 2026-12-17

### Added

- Review standalone scripts against project table preferences and scoped overrides. Use neutral review for base R, `data.table` and deliberately mixed scripts.

### Changed

- Share objects during continuous exploration and make separately resumed stages read their own inputs.
- Offer to install missing R packages in the intended environment before substituting a calculation. Keep dependency checks and installation out of analytical scripts. Preserve configured R installation defaults.
- Route requests for ongoing Core use to the optional research setup skill.
- Use the documented call on the described data. When only examples are available, report unverified assumptions and protect against returning a different quantity under the requested label. Preserve validation required by recurring workflows.

## [0.2.0] - 2026-12-14

### Changed

- Separate analytical conditions, evidence for the reader, workflow rejection rules and temporary checks. Review the formatted script before replaying it.
- Check qualified names against actual package attachments and re-exports in a fresh R process. Report conflicting and uncertain bindings separately.
- Distinguish console plots from required exports. Flag file devices for review and verify rendered output after the final run in the intended execution mode.
- Review final interactive scripts for redundant qualification, displays, imputation logs, duplicate plot exports, table construction and layout. Recheck after edits and explain retained exceptions.
- Default to tibbles and tidyverse transformations for new tables. Avoid redundant qualification of attached functions and datasets.
- Use bare expressions for interactive display and replay unchanged scripts on a temporary graphics device. Avoid redundant calculations without a specific reason.
- Check class-specific methods and native conversions before rebuilding a result by hand.

## [0.1.5] - 2026-12-12

- Organize interactive scripts around editable research decisions. Use familiar R calls, tidyverse transformations and direct model displays, adding steps when they improve readability.
- Keep sample definitions, exclusions, diagnostics and substantive conditional procedures visible. Verify technical details separately and preserve required safeguards and approval boundaries.
- Apply consistent layouts and namespace conventions to worked examples. Review newly formatted scripts in execution order and keep classroom guidance distinct.

## [0.1.4] - 2026-11-29

- Clarified how to use existing research or classroom data in worked examples and when learners need to see the generator. Distinguished requested population parameters from deliberately selected sample patterns.

## [0.1.3] - 2026-11-28

### Changed
- Refined classroom script continuity, purposeful data preparation and the review of repeated comments and reproduction-specific settings.
- Connected consequential classroom R settings to learner-facing explanations at first use.

### Added
- Included the MIT license and copyright notice in the standalone plugin.

## [0.1.2] - 2026-11-21

### Added
- Added behavioral scenarios for classroom R, reporting choices and preservation of instructor edits; these cases are prospective.

### Changed
- Preferred native or established package output over redundant custom extractors while preserving local model editability and meaningful intermediate objects.
- Clarified the classroom distinction: short guided activities in the main script, dedicated independent practice as a separate script, concise comments and informative console results.
- Specified temporary agent-side R verification without permanently embedding incidental checks in delivered analysis code.
- Tightened conditional reference loading, activation wording and research-first style examples.

### Verification
- Official skill validation passed; numerical examples of companion method skills were rerun. New behavioral cases were not independently evaluated.

## [0.1.1] - 2026-10-26

### Added

- Added scoped, optional classroom R guidance for student-executed `.R`, `.Rmd` and `.qmd` work, emphasizing familiar analyses, local inputs, coherent code and teacher-only evidence separation.

### Changed

- Applied an explicitly preferred tidyverse style consistently to new/edited CSV imports, uniform column operations and routine iteration, without converting unrelated base R code or obscuring independently editable model decisions.
- Kept analytical R scripts and Quarto notebooks free of initial mega-chunks and unrequested environment bootstrapping: literal `library()` lines for commonly used packages, `pkg::fun()` for occasional calls, and no automatic package installation, `renv`, `.libPaths()` discovery or speculative preflights by default.
- Prefer ordinary R errors and agent-side investigation over `stopifnot()`, missing-file/package wrappers or catch-all handlers in user-facing code. Retained substantive reported checks, analytical intermediates, existing project requirements and evidence-backed safeguards against silent failures.

### Validation

- Structural/semantic review passed 31/31 scoped checks plus the official skill validator; isolated synthetic `Rscript` and Quarto runs completed with expected tabulated values. These checks do not constitute a fresh independent agent-behavior wave; the prior `0.1.0` field-test gate remains historical evidence, not a new `0.1.1` result.

## [0.1.0] - 2026-10-11

### Added

- Initial portable `r-analytic-coding-principles` skill for locally editable, research-first R code in `.R`, `.Rmd`, and `.qmd` files.
- Focused references for model/figure locality, purposeful duplication, helpers, package namespaces, and proportionate verification outside the working analysis.
- Codex and Claude Code plugin manifests, plugin architecture and roadmap, and behavioral validation scenarios.

### Changed

- Tightened namespace guidance around package use frequency, base R `library(..., exclude = ...)` and `conflictRules()`, optional `{conflicted}`, and verified function resolution before removing `pkg::`.
- Strengthened preservation of diagnostic counts/fields and data-frame column provenance, following a silent `sum(NULL, na.rm = TRUE)` field-test defect.
- Clarified CFA model-syntax locality and source-preserving `.qmd`/`.Rmd` edits, including chunk labels and YAML frontmatter.
- Refined behavioral evaluation cases to reflect real masking conflicts and distinguish skill discovery from actual reading.
- Documented native Codex field tests: isolated plugin installation, explicit versus implicit activation, R/Quarto regression checks, and remaining discovery limitations.
- Shortened the skill activation description to the concise version tested against natural-language style prompts; the substantive skill body and portability boundaries remain unchanged.
- Protected otherwise-unused analytical intermediates from deletion during defensive-check cleanup, following a new adversarial final-gate finding.

### Validated

- Completed a two-wave post-fix native Codex behavioral gate with independently checked R outputs and Quarto renders, including regression cases for preserving analytical intermediates.
- Confirmed plugin-scoped behavioral saturation after two post-fix waves (4 and 6 independent scenarios), with no new material in-scope failures.
- Verified native Codex skill discovery using a natural-language request for research R coding style; automated selection without that request remains opportunistic.
