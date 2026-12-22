---
name: r-statistical-tables
description: "Build, format or audit statistical reporting tables in R for exact values, descriptive summaries, counts, percentages and model estimates, including editable flextable output. Use for reader-facing tables, leaving data integration, statistical model choice and report assembly to their respective workflows."
---

# Statistical tables in R

For a single fact consider a sentence. For patterns or changes use `r-research-visualization` when available. Keep a companion table for exact lookup, accessible equivalents or another distinct reader task.

Identify what a row represents, what belongs in each column, the intended reader and output medium. Inspect the source and any existing table specification. Start with a visible numeric result, then apply labels, ordering and rounding in a separate display step. Keep edits to the table independent of the fit.

- **Counts and percentages.** Specify the eligible population and row, column or overall denominator. Show counts and account for missing responses, multiple selections, structural exclusions and empty groups. Distinguish weighted percentages from unweighted sample sizes. See [valid responses, empty groups and reversed denominators](references/valid-percentages.md) or [model-derived group totals](references/valid-percentages.md#model-derived-group-totals). For HTML with gt, use the [formatting example](references/valid-percentages.md#when-the-project-uses-gt-for-html).
- **Continuous summaries.** Include units and observed sample sizes. Label SD, SE and confidence limits distinctly. Show quartile endpoints explicitly when reporting a median with quartiles. Check variable-specific missingness before sharing a single sample size across rows.
- **Model results.** Preserve the estimand, comparison direction, reference levels, interval method and model-specific samples. Keep raw and standardized estimates distinct. Separate adjusted levels from contrasts, label the profile or averaging weights and join each interval by its full result key (model, group, setting and quantity). Check uniqueness before reshaping. See [a compact estimates table](references/estimates.md).

For publication check the journal's current instructions and template, required language, decimal notation, colour policy and submission format. Use a single numbering and title system in the host document. For [APA tables](https://apastyle.apa.org/style-grammar-guidelines/tables-figures/tables), use a bold number and a short italic title above, clear headings, restrained horizontal rules and no vertical grid. Put general, specific and probability notes below as needed. Ensure the table still works without shading. In a combined display keep populations, ordering, precision, units, effect direction and interval definitions consistent with the figure. Prefer an editable native table when the journal requires one.

Follow the project's table package and style. Use an editable table when requested. Put shared definitions and symbols in notes. Preserve meaningful precision, align numeric columns and distinguish suppressed, unavailable and zero values. Check representative cells against unrounded results, including the smallest displayed value and every denominator type. Inspect the actual target for width, wrapping, repeated headings, split rows and notes. Report any rendering or visual checks still outstanding.
