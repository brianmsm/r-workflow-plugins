---
name: r-research-visualization
description: "Choose, design, revise or audit statistical graphics in R. Use for chart versus table decisions, visual storytelling, ggplot2, palettes, accessibility, composition and export. Leave model selection, diagnostic interpretation and document layout to their own workflows."
---

# Research visualization in R

## Decide what the reader needs

Identify the reader, their decision or question, their familiarity with the measure and where the result will appear. Infer from the brief and inspect the actual data and existing figure. Ask only when an unresolved choice would change the message, evidence or format.

- **One fact** can be a sentence. **Exact lookup** favors a table. **Pattern, contrast or change** favors a figure. Pair them only for distinct tasks, including accessible access to values.
- **Explore** with views that expose exceptions. **Explain** one main comparison per figure. Use coordinated panels when the reader must see them together. Teach an unfamiliar encoding with a worked reading. For a decision, show the relevant baseline, uncertainty and material threshold if established.
- Establish the observation unit, population, eligible denominator, weighting, missingness and the reported scale. Check what the data support before choosing a headline. A striking chart fails if its intended reader cannot recover the comparison.

Give each visible label a different job. Read the surrounding slide or manuscript with the plot. Remove text that repeats information the reader can already recover. For manuscript artwork leave the number and title to the document. For a standalone graphic name the measure once in a headline or axis. A percent sign alone never identifies the outcome. Preserve the base, uncertainty and necessary attribution.

For fitted results, map the verified prediction or contrast rows and supplied limits directly. Preserve the conditioning values, target mix and interval type in labels or the caption. Group curves by the full profile and break them at unsupported regions. A smoother fitted to raw rows can silently replace the adjusted result. If contrast limits are missing, obtain them from the analysis before drawing intervals.

Even for a style edit, check that the encoding preserves the comparison. For bars encoding magnitude by length, keep a zero baseline.

## Read for the current decision

- [Choose the display and tell the story](references/reader-and-encoding.md) for a new figure, redesign, chart family, composition or a questionable graphic.
- [Colour and accessible scales](references/colour-and-access.md) for categories, gradients, diverging scales, highlighting and non-colour cues.
- For a standalone graphic, check [title and label ownership](references/labels-and-publication.md). For a journal or APA submission, [plan captions and notes](references/labels-and-publication.md#plan-a-manuscript-submission).
- For coordinated views, check [panel composition](references/panels-and-delivery.md#when-a-second-panel-earns-its-space). For print, slides or web, [verify the exported rendering](references/panels-and-delivery.md#deliver-the-rendering-the-reader-will-see).
- [Incomplete pairs](references/paired-change.md) for repeated measurements, especially when only some people contribute to the change. [Interval plots](references/intervals.md) for estimated contrasts and uncertainty.

Keep each plot's mappings, layers, labels and theme editable in one runnable block. Start with ggplot2 when appropriate. Add another package for a specific unmet need. Use a named plot when revising, combining or exporting.

Verify plotted values against the analysis and inspect the actual render at its intended size. Preserve material limitations. Distinguish generated code, numerical checks, visual inspection and reader testing in the handoff.
