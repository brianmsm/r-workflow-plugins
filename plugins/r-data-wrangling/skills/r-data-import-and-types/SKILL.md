---
name: r-data-import-and-types
description: "Use when importing research tables into R, including large files and Parquet datasets, or correcting identifiers, column types, value labels, factor levels, dates, or missing-value codes; also when exporting a derived table with its metadata. For joins, reshaping or grouped aggregation, use the transformation skill."
---

# R Data Import and Types

Produce an inspectable table or lazy query and a deliberate analysis representation without losing the meaning of the original columns. Use a reader that preserves the required fields and fits the requested style. Keep native R calls visible and editable. The optional `r-analytic-coding-principles` skill supplies broader coding conventions; this skill works independently.

## Establish the Input Meaning

- Identify the format, relevant worksheet/range or delimiter, expected row unit and identifiers. Use the available dictionary or supplied rules to distinguish identifiers, measurements, nominal/ordinal categories, dates and missing reasons. Numeric storage and value labels do not establish measurement level.
- Preserve the original files. Keep the imported object when the analysis needs to compare source and derived values. Preserve the mapping when changing column names. A path or schema that the user has not supplied is an unresolved input, not something to invent.
- Ask only for ambiguities that would change meaning and cannot be resolved from authorized inputs. Continue the unambiguous work.

## Inspect the First Read Before Drafting

Respect explicit instructions and project requirements. Preserve existing file conventions. For new work, use project preferences and local practice before defaulting to tidyverse. In optional project-root `RESEARCH.md` settings, distinguish `table-style` from preferred `engine`. Personal `RESEARCH.local.md` values override individual fields except a shared required style.

1. Check size, format and available memory before reading. For [large, uncertain or partitioned inputs](references/import-and-export.md#bounded-reads), start with metadata and a bounded projection. For ordinary in-memory CSVs in a tidyverse workflow, try `readr::read_csv(path)` in the inspection session when no special parsing rule is known.
2. Check that the inferred types and imported values preserve the identifiers, categories and missing reasons needed for the audit. Reuse the call if it preserves those distinctions. If a distinction is lost, verify the smallest parser change that preserves it. Use parser diagnostics to investigate a warning or a discrepancy with the source.
3. When the reader preserves the needed distinctions, put analytical recodes in a visible step after import. Convert fields using their meaning and the downstream API. Preserve missing reasons before collapsing them to `NA`, declare substantive level order and keep metadata consistent with any recodes. `as.numeric(factor)` returns level positions.

## Read Only the Relevant Reference

- [Ordinary CSV audit](references/import-and-export.md#ordinary-csv-audit) for known files with documented missing or unexpected codes.
- For leading zeros, check [delimited text](references/import-and-export.md#delimited-text) before parsing. See [documented exceptions](references/import-and-export.md#delimited-formats-with-documented-exceptions) for distinctions the ordinary read loses. The same reference covers [Excel, names and dates](references/import-and-export.md#excel-names-and-dates) and [export](references/import-and-export.md#export-meaning).
- [Labels and missing values](references/labels-and-missing-values.md) for labelled inputs, incomplete labels, SPSS user missings or tagged `NA`.

## Inspect and Hand Off

For a supplied file, show the audit findings (such as repeated records and missingness counts) and the agreed treatment. Verify types, parsing and transformed values in an inspection session. If a parsing issue affects interpretation, explain the affected fields and values. Keep a dictionary read when it drives a recode, label mapping or requested output. Only a required intake policy calls for rejecting future files.

For an export, use a declared derived destination and verify a small read-back of consequential fields. RDS retains ordinary R classes/attributes; CSV alone does not retain the dictionary. Report the row unit, key, consequential conversions, missing-value policy, retained metadata and unresolved semantics.

Use `r-data-transform-and-integrate` for joins, recoding across tables, reshaping and aggregation. Inferential missing-data treatment belongs to applied analysis; scoring validity and item treatment belong to psychometrics. Recognizing a missing code does not choose an imputation or scoring rule.
