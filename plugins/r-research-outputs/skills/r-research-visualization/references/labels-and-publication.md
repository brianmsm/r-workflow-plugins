# Edit the whole display

Read the page, slide or dashboard as the audience will see it. Cover one label at a time. If nothing needed to interpret the display disappears, remove it. Check again if the figure will travel on its own.

| Situation | Keep |
| --- | --- |
| The slide headline already states the finding | Omit the plot title. Use only a subtitle if a condition such as “First-time applicants, autumn intake” changes the reading. |
| Manuscript image for Word or Quarto | Keep the figure number and editorial title outside the image. Name the outcome on the axis, e.g. “Applications resolved” with percentage ticks. |
| Standalone graphic | Use a plain headline such as “Percentage of applications resolved by region” without a figure number or editorial italics. Percentage ticks then suffice. Add a subtitle only for a separate qualification needed before reading the marks. |
| Panels share context | One overall title if needed. Name the varying measure or group in each panel. |
| Ticks say 0%, 25%, 50% and the title says what was measured | Omit an axis title that would only say “Percentage”. If the base remains ambiguous, name it once. |
| Categories name themselves but the numeric unit is unclear | Drop the category axis title. Keep a label such as “Change from baseline (points)”. Retain axis names where reversing the mapping would change the interpretation. |
| Marks carry direct group names | Remove the redundant legend. Retain a key for any remaining unfamiliar encodings. Label individual values selectively for lookup or close endpoints. |
| Readers need provenance, exclusions or definitions | Put them in a caption or host note. Keep a qualification that changes the conclusion beside the claim. |

Use [labs](https://ggplot2.tidyverse.org/reference/labs.html) with `NULL` to remove inherited labels. For example, on a slide already headed “Share waiting by region”, the [share panel](panels-and-delivery.md) can use `share + labs(title = NULL, subtitle = "Among eligible residents")` if eligibility is not stated elsewhere. A file exported separately may need the fuller title. Match positions, limits and breaks to the same units. For 0.28 on a 0–1 scale use `scales::label_percent()`. For 28 on a 0–100 scale use `scales::label_percent(scale = 1)`. Check that the mark occupies the expected fraction of the axis even when its text label is correct.

## Plan a manuscript submission

1. Read the target journal's current author instructions, article type and template. Check language, conventions for decimal marks, abbreviations and units, column width, accepted files and colour in print versus online. Apply its requirements over generic style defaults. If the journal is unknown, describe the provisional choices without claiming compliance.
2. For [APA figures](https://apastyle.apa.org/style-grammar-guidelines/tables-figures/figures), place the bold figure number and brief italic title above the image. Keep the key inside the figure and necessary notes below. In Word or Quarto let the document supply the number, title and notes. When delivering artwork alone for insertion, suggest the title in the handoff or a source comment. Embed editorial text only when the requested deliverable or publisher requires a complete composed figure. Check what its caption actually renders. Preserve direct labels and units inside the graphic. Use the manuscript language consistently for titles, axes, categories, keys, notes and alternative text.
3. For monochrome use distinguishable shapes, strokes or labels. If colour is allowed, ensure the meaning survives grayscale reproduction. Check the [final export](panels-and-delivery.md) in the actual page. Preserve an accessible alternative that conveys the result.
4. Mention each display in the text and interpret its main implication. A plot can reveal a trajectory while a companion table provides the denominators at each wave. A table repeating every labelled mark needs a concrete reason such as an accessible alternative. When exact lookup is the only purpose, use `r-statistical-tables` if available. Verify both displays against the same unrounded estimates before submission.
