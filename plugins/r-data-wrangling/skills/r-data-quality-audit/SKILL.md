---
name: r-data-quality-audit
description: "Use when auditing an existing research dataset in R for documented data-rule violations, missingness, duplicate records, or unusual survey response patterns. Produce reviewable findings and a decision record before any corrections or exclusions."
---

# R Data Quality Audit

For a research script, use `r-analytic-coding-principles` when available to decide which checks belong in the delivered code.

## Define what the audit can establish

- Name the row unit, expected key, and units used for reporting and decisions. For repeated surveys, a row may be a submission, the expected key may be participant and wave, and an item finding concerns a cell. Report each count with its own unit and denominator. An absent scheduled visit requires a roster or schedule to establish.
- Use the instrument, protocol, and versioned data dictionary to define checks. Record field meaning, representation, measurement units, valid codes and ranges, missing reasons, applicability and skip rules, and source or derivation. For pattern checks, establish item presentation order and comparable response options. Mark undocumented rules as unresolved. [DDI-Codebook](https://ddialliance.org/ddi-codebook)
- Work from a read-only source snapshot with record locators. Use authorized local data and keep row-level evidence in its approved location. Use aggregate summaries cleared for disclosure and public or synthetic fixtures in examples. Omit private paths, identifiers, item-level responses, and source extracts from shared artifacts.

## Check documented rules

Check missing or blank key components and repeated complete keys. Separate exact repeats within a declared set of source fields from conflicting values under a key expected to be unique. Check legitimate repeats at the declared row unit. A repeated key establishes a uniqueness violation only when the protocol requires that key to be unique.

Check allowed values, units, impossible dates or sequences, and skip consistency against documented rules. Keep expected skips, eligible unanswered items, explicit missing codes, and unexpected values distinguishable. Use the eligible opportunities for missingness rates. Record overlapping flags independently. A conflicting submission can also contain an invalid code. Count both findings and distinguish the affected rows from the people excluded under the agreed rule. If the protocol leaves eligibility unresolved, show the competing counts before choosing a rule.

For large or lazy inputs, run supported counts against the full intended population at the source. Bound any returned examples and label partial checks. A preview cannot establish uniqueness or absence of violations. Use `r-data-import-and-types` for representation or parser issues and `r-data-transform-and-integrate` to implement agreed recodes, joins, reshaping, or aggregation.

## Review unusual responses in context

Use a descriptive measure that fits the instrument and collection context. A long run of the same raw response option, little within-person variation, unusual duration, or a failed attention check provides evidence for review. Review an extreme but allowed value in context. Record the eligible and observed item counts, verified timing units, and any cutoff with its rationale. Calculate runs in actual presentation order within comparable blocks, with an explicit rule for gaps and skipped items. Identical answers can be substantive, and different indicators detect different patterns. Leave unsupported cutoffs unset and investigate agreement or disagreement with complementary evidence. [Meade and Craig](https://doi.org/10.1037/a0028085), [Goldammer et al.](https://d-nb.info/1353806626/34#page=1)

## Hand off findings and decisions

For a reader-facing overview, compare rates by wave or item with eligible denominators using `r-research-visualization` if available. Use `r-statistical-tables` for exact issue counts and keep record-level locators in the restricted audit.

Keep the source table and the diagnostic evidence available separately from any derived analysis data. For each consequential finding, retain the rule or metric, unit and locator, observed evidence, scope, and review status. Summarize counts and denominators alongside what remains uncertain. Record proposed fixes or exclusions as pending until an approved rule or explicit decision applies. Apply authorized changes separately with an audit trail. When a judgment call affects analysis, report the impact of the decision on the sample and compare results with a defensible alternative where appropriate.

Use the [synthetic survey audit](references/survey-audit.md) for a runnable example that preserves key and cell findings, shows missingness denominators, and calculates response runs without deleting observations.
