# R Research Outputs

**Release 0.1.0** · `r-research-outputs-v0.1.0`

Use either skill independently with the project's data or a verified results object.

| Request | Skill |
| --- | --- |
| Show a distribution, paired changes or estimates with uncertainty | [Research visualization](skills/r-research-visualization/SKILL.md) |
| Report exact values, valid denominators or model estimates | [Statistical tables](skills/r-statistical-tables/SKILL.md) |

For a manuscript or slide, [edit labels in context](skills/r-research-visualization/references/labels-and-publication.md) before export.

For a matched figure and table, start both from the same unrounded rows and verify the same population, order, contrast direction and intervals. A chart shows the pattern. The table lets readers recover exact values. Keep both when those roles matter.

Use the [display guide](skills/r-research-visualization/references/reader-and-encoding.md) to choose between text, graphics and tables. See [colour and access](skills/r-research-visualization/references/colour-and-access.md) and [panels and delivery](skills/r-research-visualization/references/panels-and-delivery.md) for worked examples. They use ggplot2, colorspace, scales and patchwork for specific tasks. The tables use dplyr, flextable and an optional gt display for HTML. Use existing project tools when suitable. Resolve analysis choices upstream and leave document assembly to the publishing workflow.
