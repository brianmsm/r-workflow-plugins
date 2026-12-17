---
name: quarto-report-design
description: "Start, design or revise Quarto reports. Guide choices about audience, evidence, narrative, technical depth and delivery. Also use for scientific talks (conferences, seminars, defenses) and teaching explanations or activities across formats, including native slides, handouts and web lessons. Excludes routine QMD syntax, format/project YAML, rendering and unrelated prose editing."
---

# Quarto Report Design

## Operating Workflow

1. Infer what the audience must decide, evaluate or learn from the request and project. Use the stated medium, public or internal scope, depth, local terminology, punctuation, reviewer comments and contractual objectives. Work from known preferences without requiring an outline.
2. Keep the current editable artifact and use its medium's authoring and inspection tools. Before regenerating, check both source and editable output for later user edits. Reconcile them or review a separate candidate if preservation is uncertain.
3. For prose-only work, leave calculations, chunks, captions, cross-references and generated outputs unchanged. When the task includes changing an artifact, revisit the affected text and evidence links.

## User-Supervised Decisions

Proceed with routine edits, stating any bounded assumption. Cut repeated prose first. Preserve the argument, objectives, claims, limitations and central displays. Seek direction before an unrequested change to any of the following.

- **Purpose or delivery** — changing audience, required medium or approved depth, including through a separate version.
- **Scientific meaning** — changing objectives, hypotheses, observational unit, interpretation, recommendations or an analysis sequence that carries the argument.
- **Access to central evidence** — removing, merging or substantially shortening central sections, findings, diagnostics or appendices, or putting a decision-critical qualification behind a collapsed control.

## Start a report

Use the request, agreed brief (including `RESEARCH.md` when present), templates and output settings. In `research-settings-v1`, `guidance` and `code` govern chat replies only. Choose document depth and code visibility from the report brief. Skip intake for revisions and clear briefs. If the user delegates choices, state reasonable defaults and proceed.

**“Help me set up a report” starts a conversation.** When the user wants guidance or a consequential choice remains open, recommend a path and ask only what is missing in one short round in the user's language. Offer defaults, customization or a free answer. End with the choices and wait for the reply before creating files or rendering. Skip YAML and outlines unless requested.

- **Reader and purpose.** Ask what the reader needs to do. Offer the relevant paths below in plain language, such as deciding, assessing a study, doing both or auditing the analysis.
- **Delivery.** If it affects the work, offer a reading format such as HTML, editable Word or fixed-layout PDF. Respect required templates and multiple targets.
- **Customize on request.** Offer control over emphasis, evidence sources, code visibility, supporting detail and visual conventions. Keep settled choices.

Apply choices to this report. When asked to create a file or draft, proceed once the essentials are clear. Save recurring preferences only on request. A reader profile does not require a Quarto build profile or study setup.

## Profile Defaults

For a report, use the lightest profile that serves the primary reader. Keep an approved structure. Without a clear decision-making task, an analytical R/Quarto report often needs an academic argument with technical support.

| Reader task | Main path | When to consult the guide |
| --- | --- | --- |
| Make a decision (executive) | Decision, finding, implication and next step. Move extended methods to supporting detail. | [Executive structure](references/executive-report-structure.md) for decision reports, linked reading guides, method comparisons, grouped tables, contrasts and transformed metrics. |
| Communicate research or technical evidence to decision makers (mixed) | Keep the academic or technical structure, descriptive headings, methods, central displays, interpretation and limitations. Use plain explanations and visual guides to make the evidence easy to follow. | Use the [academic](references/academic-report-structure.md) or [technical](references/technical-report-structure.md) guide for structure. Use [executive reading aids](references/executive-report-structure.md#executive-academic-pattern) for complex comparisons. |
| Assess a research claim (academic) | Organize methods and findings around objectives, questions or hypotheses. | [Academic structure](references/academic-report-structure.md) for research reports, theses, manuscripts and methodological arguments. |
| Review an analysis (technical) | Expose assumptions, model behavior, diagnostics and consequential checks. | [Technical structure](references/technical-report-structure.md) for review, audit, diagnostic evidence and reproducibility. |

Treat executive-academic and academic-executive alike unless the user specifies an emphasis. When a decision is central, a brief recommendation can lead into the academic argument. For academic sections, prefer descriptive noun phrases naming the topic or comparison over direct or implied questions. Reserve headline claims and selective compression for a purely executive brief by default. A profile alone never authorizes extra analysis or publication.

## References

- For a talk in any medium, [plan for the audience and time](references/slide-deck-design.md#first-decide-the-communication-situation). When [revising a slide](references/slide-deck-design.md#continue-or-revise-an-existing-deck), preserve the surrounding argument. For rehearsal, [check delivery](references/slide-deck-design.md#design-for-delivery-and-failure).
- For a lesson, handout, example or activity that teaches a distinction, addresses a misconception or develops interpretation, use [teaching explanations and activities](references/pedagogical-communication.md).
- **Before authoring a new or substantially restructured teaching deck, read both the slide and teaching guides.** For a narrow edit, read only the relevant guide. Ordinary reports need neither.
- For basic checks of headings, captions, alt text, color, navigation and legibility, use the [transitional accessibility checklist](references/accessibility-basic-checklist.md).

## Cross-Profile Rules

### Build the argument

Organize major report sections around the reader's questions. Open with the point at issue, introduce the object, variables and comparison before the numbers, then tell the reader what to notice in each table or figure. Interpret the evidence and close with the implication, limitation, decision or transition. Read adjacent paragraphs, headings, displays and notes together. Cut empty announcements and repeat a value only when it helps interpretation or independent lookup. Keep software steps and editorial history out of the organizing sequence unless the process itself is under review.

Link each central claim or recommendation to the evidence for its objective. For long comparisons, consider a selective linked guide. Introduce supporting calculations, specifications and inventories by explaining what they help the reader check. With optional sections closed, the main argument and every limit that could change the decision must remain clear.

In public outputs, describe the current result using substantive names first. Retain a traceable mapping to internal identifiers. Keep pipeline states, hashes, receipts, editorial history and sensitive operational IDs in internal records unless the reader needs them.

### Protect the meaning of the evidence

- **Scope.** Preserve source values, observational unit, population and denominator across prose, displays and conclusions. Unknown or unclassified cases stay distinct from absence. Label lower bounds and percentages conditional on classification. A classified subtotal cannot stand for the full population.
- **Measures.** Define consequential terms at first use. For a derived measure, identify the original variables, transformation, handling of missing values, scale and analytical role.
- **Diagnostics.** Explain why each check matters and what its result can establish. Keep fit, measurement or classification, association and prediction claims distinct. Attribute mandated rules and explain which criteria are necessary, sequential or cannot compensate for one another. Distinguish an unevaluated criterion from a failed one. Never invent thresholds, prerequisites or trade-offs.
- **Model findings.** Lead with the comparison in the reader’s units and what its uncertainty permits. A change after adjustment alone cannot establish why estimates differ. If an average masks different subgroup patterns, introduce the conditional findings and name the population the average describes. Use the same verified result for inline numbers, captions and displays. After rendering, trace a central comparison back to its source row, including direction, sample, scale and limits.
- **Combined views.** Showing existing estimates together does not produce a pooled estimate. Compute a new summary only within authorized scope, verify it against the actual data and state method, population, weighting and limits. Otherwise show the available estimates and explain gaps. Leave unestimated groups out even if the contents or panel layout suggests a complete comparison.
- **Displays.** Label what each table or figure represents — observations, a transformation, a diagnostic, a teaching illustration or a process. For transformed scores and contrasts, show the reference, direction, units, neutral value and relevant uncertainty. Retain original values when interpretation depends on them. Keep labels, populations and scales consistent and readable across related displays.

## Code Visibility

Separate what readers need to inspect from what they need to see immediately. Keep raw console output out of polished and executive bodies. Retain it when the output itself aids technical inspection. Suppress routine messages and warnings only when they carry no diagnostic evidence.

For technical, reproducible, debugging, auditable or mixed HTML, default to folded, inspectable source. For an HTML-only Quarto document, merge these settings into existing metadata. In a multi-format document, preserve the other targets and their visibility rules.

```yaml
format:
  html:
    code-fold: true
execute:
  echo: true
```

Respect explicit visibility requests and existing chunk outputs. Reserve global `echo: false` for reader-only executive or academic reports, cases where the same source is available elsewhere, or an explicit request to hide it.

## Boundaries

Keep the evidence sequence and rendered reading experience here. For R figure construction or table formatting, consult `r-research-visualization` or `r-statistical-tables` when available.

| Quarto production task | Skill |
| --- | --- |
| QMD syntax, cells, labels, options, citations, cross-references, captions, equations and callouts | `quarto-authoring-core` |
| `_quarto.yml`, `_metadata.yml`, shared metadata, profiles, parameters, render targets, resources, output directories and project organization | `quarto-project-configuration` |
| Format YAML, themes, CSS/SCSS, reference documents, templates, includes, extensions and Reveal.js effects | `quarto-format-configuration` |
| Cache, freeze, long renders, seeds, external computation, precomputed artifacts and pipeline escalation | `quarto-computation-performance` |
| Render failures, logs, YAML, chunk, LaTeX or Typst errors, missing files, broken links, screenshots, browser inspection and output verification | `quarto-render-troubleshooting` |
| Bento-native layouts, motion, synchronization and migration | `quarto-bento-workflow` when available |

Keep Quarto-Bento audience, narrative and teaching decisions here. Ordinary communication design requires neither Bento nor format tooling. Leave scripts, assets, reusable templates, full accessibility audits, deployment and general academic writing to their own workflows.

**Before delivery**, check objectives, central claims, numbers, figures, captions and linked evidence against the actual sources. Report source review, completed rendering and visual inspection separately, claiming only checks performed.
