# Choose a display from the reader's question

First finish this thought in ordinary language. “The reader needs to compare ___ with ___, in ___ units, to decide ___.” For open exploration, name the uncertainty instead of inventing a conclusion. Inspect totals, sampling units, comparable groups and missing values before sketching.

## Choose the easiest comparison

| Reader task | Start with | What can go wrong |
| --- | --- | --- |
| Recover one number or a few exact values | A sentence or a small table with units and bases | A chart forces unnecessary decoding. Use a table for exact retrieval across several dimensions. |
| Compare a few category rates | Start with horizontal bars from zero for a general audience. Use aligned dots for close comparisons or a crowded list. | Each dot represents one category on a common numeric scale. Label each category and identify the rate. |
| Rank groups or compare small differences | Ordered horizontal dots or bars on one axis | Preserve temporal or ordinal order when meaningful. Show uncertainty when ranks are unstable. |
| Compare distributions | Observations, histograms with common breaks, ECDFs or boxplots with sample sizes | A bar of means hides spread. Check smoothing and sparse tails. Density area hides unequal counts. Describe quartiles and whiskers when unfamiliar. |
| Follow a trajectory | Points and lines at real time spacing | Separate cohorts from repeated individuals. Break lines across unobserved periods unless interpolation is justified and identified. |
| Examine an association between two quantitative variables | Scatterplot with one point per paired observation, transparency or binned counts | Overplotting hides density. Identify model-based curves and their support. Association alone cannot justify causal language. |
| Assess a target or effect | Dot and interval with a meaningful reference | Name the interval and baseline. Compare effects using their contrast, not separate significance labels. |
| Locate a pattern across two dimensions | Ordered heatmap with a legend or small multiples | Distinguish missing from zero. Keep common colour limits for comparable panels. |
| Find a geographic pattern | Map if location matters, otherwise a ranked plot | Use comparable rates for area shading with exposure and uncertainty considered. Area can dominate attention. |

## Parts of a whole

A flat pie or ring is defensible for a coarse share of **one** known positive total with a few distinct, mutually exclusive, exhaustive, nonnegative categories. Label shares directly and name the base. “Did one option account for most responses?” can work this way. For “Which of two similarly sized options leads, and by how much?” use aligned positions or lengths. For profiles across groups, align the focal segment of a 100% bar at a common edge, preserve category order and show each base. Middle segments are difficult to compare.

Consider a survey with 60 eligible people, 30 yes, 20 no and 10 missing. Yes is 60% of valid answers but 50% of eligible people. A majority of respondents does not establish a majority of those eligible. If multiple selections are allowed, show separate rates per eligible person. Their sum may exceed 100%.

## Integrity rules

- Never normalize overlapping categories into a purported partition, silently drop a missing category, or encode an undefined rate as zero. Check filters after interaction, including totals and captions.
- Never truncate a magnitude bar's zero baseline. Use a dot plot for a narrower positional range and show context for small changes. For bars encoding departures from a target, plot signed differences with zero at the target.
- Never create an apparent relationship by independently scaling two vertical axes. Align panels by time or use a defined index. A one-to-one unit conversion of the same quantity is a different case.
- Never use perspective, exploded slices, decorative 3D or pictogram scaling that distorts quantitative comparisons. With bubbles, map magnitude to area. Use position when precision matters.
- Never conceal exclusions, clipped intervals, a reversal of scale, suppression or changes in units. For a visual zoom in ggplot2 use `coord_cartesian()` when statistics should retain the full sample.

## Tell a supported story

Give the eye an entry point, a comparator and a reason to qualify the reading. Use the [title or surrounding document](labels-and-publication.md) for the key finding or question. Add population and period only where needed. Label the relevant mark, then reduce competing emphasis. Leave exceptional or contradictory observations visible. A visible caption can explain method and scope while prose interprets the consequence.

For a briefing on the survey above, “Six in ten valid responses were positive” needs the base and missing count beside it. A technical appendix may instead show counts and both denominators. A lesson can pose the denominator question before revealing the percentages. Avoid three versions of the same answer on one page.

See [Wilke on proportions](https://clauswilke.com/dataviz/visualizing-proportions.html) and [story](https://clauswilke.com/dataviz/telling-a-story.html), [ONS chart types](https://service-manual.ons.gov.uk/data-visualisation/chart-types), [Franconeri et al.](https://pubmed.ncbi.nlm.nih.gov/34907835/), [pie variants](https://www.tableau.com/research/publications/judgment-error-pie-chart-variations) and [axis truncation](https://www.tableau.com/research/publications/truncating-y-axis-threat-or-menace).
