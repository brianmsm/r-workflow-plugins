---
name: r-data-transform-and-integrate
description: "Use when recoding, joining, stacking, reshaping or aggregating research tables in R, including large or lazy tables, especially when keys, repeated observations, missingness or the unit of observation could change. Implements declared data rules; does not choose imputation, score validity or inferential models."
---

# R Data Transform and Integrate

## Establish What a Row Means

Identify the table that defines the retained population and the inclusion rule. For each input and the target, specify the row unit and full key. Separate participant, occasion and group variables. Preserve the originals and inspect types, labels and missing codes. Use `r-data-import-and-types` if their meaning is unclear.

Distinguish exact duplicate rows, repeated measurements and conflicting records before resolving a repeated key. Two visits can share a participant ID. Even a repeated participant–occasion pair may need a trial or rater key. Never deduplicate just to make a join or pivot succeed.

Implement rules supplied by the researcher, dictionary or method. Avoid global deletion of incomplete rows, changes to default NA behavior and invented missing-item thresholds. If a finding leaves a rule unresolved, defer the affected transformation and report the diagnostics that remain valid.

## Apply the Relevant Operation

Keep intermediate tables or queries available for inspection. Follow explicit instructions and required project rules. Preserve the edited file's conventions. For new code honor a stated table preference, then local practice. If present, read project-root `RESEARCH.md` and `RESEARCH.local.md` for [style and execution choices](references/table-execution.md). With no guidance, prefer readable dplyr and tidyr pipelines, one verb per indented line. The examples below use local dplyr semantics.

For [base R or data.table](references/table-execution.md#in-memory-joins), check matching and mutation rules. For [large tables, lazy queries, timeouts or freezes](references/table-execution.md#choosing-where-to-run), assess the operation and resources before execution. Preserve the requested style where feasible and discuss consequential switches first.

### Filter and recode

- Use `filter(eligible)` for confirmed inclusion. To exclude confirmed withdrawals while keeping unknown status, use `filter_out(withdrawn)` when available. `filter(!withdrawn)` also drops unknowns. Follow the study rule for missing status.
- Show the mapping, cut points, units and level order in `mutate()` or `case_when()`. Handle missing and unexpected codes under the agreed rule before assigning a residual category. Use `across()` only for columns sharing the same rule. Show counts when they explain a recode or exclusion.

### Join and stack

For a join, specify the keys, expected cardinality and missing-key policy. Inspect missing components, duplicate keys and unmatched rows on both sides. Use the same matching policy for coverage checks and the join.

- **Multiplicity.** In local dplyr, set `relationship` when enforcement protects the intended row unit. A many-to-one check can pass even with duplicate lookup keys that nobody matches.
- **Coverage.** A left join with `unmatched = "error"` checks unused right rows. To find visits without a registry match when missing IDs must stay unmatched, use this check with `dplyr` loaded. Use the same `record_id` key and `na_matches = "never"` in the join itself.

```r
visits |>
  anti_join(registry, by = join_by(record_id), na_matches = "never")
```

Before `bind_rows()`, align schemas, units, missing codes, label maps and occasion identifiers. Retain source when it matters. Use a keyed join for participant identity because `bind_cols()` aligns positions.

### Reshape and compare periods

Identify the columns encoding participant, occasion and item. Check for duplicate cells before widening. Preserve recorded missing values and distinguish them from absent records. Averaging duplicates or filling gaps with zero requires a substantive rule.

For calendar changes, match the exact preceding period. For full windows, check every required period within each unit. A previous row can skip a gap and a window can span both endpoints while missing an interior period.

### Aggregate

State the new unit, eligible observations, handling of repeats, denominator, supplied weights and result for an all-missing group. Keep usable counts beside the estimates. Distinguish records, people and observed responses. A site mean supports a site-level description. Treating it as an independent observation for each participant changes the question.

## Conditional References

For local tables with known keys, codes and eligibility, use the rules above directly. Exact duplicate removal, filtering specified periods and counting valid rows need no further reading. Open a reference for a remaining decision or a worked example.

- For [eligibility with unknown status](references/recoding-and-aggregation.md#keep-or-exclude-rows), including older dplyr versions, or [recodes with unexpected values, cut points or level ordering](references/recoding-and-aggregation.md#visible-recodes), check the corresponding rule.
- For [unclear denominators, weights or unresolved all-missing groups](references/recoding-and-aggregation.md#aggregation-changes-the-unit), check which records enter the result.
- Consult [joins and binding](references/joins-and-binding.md) for conflicting keys, match counts with missing fields, native constraints beyond those above or differing input dictionaries.
- Consult [repeated observations](references/repeated-observations.md) for reshaping, duplicate cells, schedule completion or gaps that could change a calendar result.

## Verify and Hand Off

In a separate R run or inspection session, verify row counts, keys, coverage and transformed values. Keep consequential transformations and counts visible in the analysis. Approval for the current records alone does not warrant an assertion about future inputs.

Report which rows were retained, expanded or collapsed, consequential recodes, denominators and unresolved conflicts. Carry forward relevant occasion and design variables.

Refer inferential missing-data methods and sampling variances to applied analysis and score validity to psychometrics. A supplied deterministic rule requires no companion plugin. For broader coding guidance, `r-analytic-coding-principles` is optional.
