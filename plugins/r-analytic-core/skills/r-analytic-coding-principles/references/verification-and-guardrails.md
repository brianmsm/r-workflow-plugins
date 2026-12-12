# Proportionate Verification and External Guardrails

Read when checking live R objects, editing potentially consequential statistical code, reviewing joins/inputs, or deciding whether checks belong in the analysis source. The aim is **evidence-based verification without permanent defensive scaffolding for every possibility**.

## Distinguish Four Kinds of Check

| Question | Preferred placement | Why |
| --- | --- | --- |
| Does a column or object exist **right now**? | Inspect with R tools or available session access | One-time agent fact-finding is not necessarily research output |
| Are joins, exclusions, or duplicates part of the research justification or **reported result**? | Retain the supplied descriptive statistic in the analysis | Supports a methodological decision or reported denominator; not merely a throwaway guard |
| Does the workflow require rejecting future inputs? | Keep a targeted safeguard only for a stated or established rejection rule | An issue in the supplied data calls for analysis and resolution. It does not create an intake policy. |
| Do duplicated model sections remain mutually consistent where intended? | Review affected sections and, if needed, test using external tooling | Intentional differences must not be overwritten mechanically |

**Removing a temporary guard never authorizes dropping or replacing an analytical step or a report-facing statistic.** Preserve names, meanings, and values of requested tables/results unless the user authorizes a substantive change. Different quantities (number of distinct matching keys, number of matched rows, total records) are not interchangeable.

**Preserve existing analytical work.** A joined dataset or a diagnostic can be worth reopening even when no later line uses it. Ask before removing one. In new code, decide which objects need that role. Show a one-time result directly when the display suffices.

**Verify the supplied inputs.** Inspect even silent failures, such as a missing column returning `NULL`. Fix an actual error in the analysis or explain the unresolved issue before proceeding. A new export, a package update or a different result on another dataset is outside an ordinary interactive assignment.

## Where diagnostic evidence belongs

A successful call says little about whether its result is trustworthy. Choose the evidence by the decision it supports.

| Situation | What to keep |
| --- | --- |
| The investigator needs to judge a result | Place the relevant display beside the calculation. For example, show expected cell counts when evaluating the chi-square approximation. |
| A check reveals a material problem | Expose the affected cases or estimates, the consequence and any agreed remedy. Leave an unsupported result unresolved. |
| A method needs a diagnostic only under particular circumstances | Explain the trigger, the targeted call and how the evidence bears on the decision. Run it when applicable. Put an optional investigation in its own block. |
| A check only established that a command completed as expected | Keep the technical check in the inspection session. |

Review existing code for unique information before shortening it. A summary can reproduce an estimate while omitting its denominator, a residual pattern or a failure count. Compare the affected results before substituting one view for another.

## Inspect Through Tools Before Writing Defensive Code

When user authorization and tools permit, inspect the actual object/inputs using a connected R session or an appropriately scoped `Rscript` run. Examples of **temporary inspection commands**, not blocks to inject automatically into a report:

```r
names(staff)
str(staff$site_id)
sum(is.na(staff$site_id))
anyDuplicated(staff$site_id)
```

Inspect key formats, uniqueness, match coverage and unmatched records in the inspection session. When the workflow explicitly requires rejecting multiple matches from an external registry, express that contract at the join.

```r
joined <- schools |>
  dplyr::left_join(registry, by = "site_id", relationship = "many-to-one")
```

The constraint allows each school row to match at most one registry row. It does not ensure complete coverage, correct identifiers or nonmissing keys. If the right side is already unique by construction and the task needs no extra validation, use the ordinary join.

A call via `Rscript` usually starts a different process and may not share live objects or package state with an interactive R session. First establish whether the command is checking the current in-memory object, reconstructing it from known files, or merely parsing source. If inputs are unavailable, report the gap; don't invent a passing diagnostic.

### Verify Separately, Then Run the Delivered Script

- **Test outside the deliverable:** use the actual supplied files in an R session, terminal/stdin or a throwaway QA file. Run the ordinary reader before applying candidate overrides. Inspect the types, identifiers, parse problems and dictionary conventions. The script can report unexpected values and duplicate keys while schema and parser checks run separately.
- **Check the final source against the evidence:** compare candidate calls outside the script. For each optional argument or guard still in the draft, identify what the delivered analysis would lose without it. Remove options and checks that only served the inspection. Run the exact final source after edits. For overlapping tables, identify whether they compute the same quantity and reuse that result across outputs. Use native extractions on the actual fit before writing a custom calculation.
- **Honor the intended workflow:** finish diagnostics that remain valid while a research decision is pending. A fresh-session rerun on known inputs verifies reproducibility. A recurring intake contract may also require rejecting incoming files before publishing results.
- **Choose a meaningful execution scope:** a clean `Rscript --vanilla` run can verify the documented source order. Keep the invocation in the test session. Mention an unusual execution requirement in the handoff only if it affects the reader. If a pending decision or external dependency prevents a full run, verify the completed sections with their necessary upstream objects and state exactly what was tested.
- **Communicate findings.** Report material warnings and limitations. Retain the diagnostics that inform interpretation or teach a requested procedure. A check used only to establish that a call succeeded belongs in the inspection session.

## When Persistent Guards Are Justified

Ask what the condition decides. A scoring rule decides which responses contribute to a score. A guard decides whether to run a call or accept its result. For a supplied dataset, verify the latter outside the source, including checks written as assertions, fallback values or conditional exports.

For example, after resolving a repeated key, inspect the retained rows and their counts in R. Show the repeated records and the agreed transformation in the script. Even when the original file contained duplicates, a stop on a future duplicate requires a separate instruction to reject incoming files.

Keep targeted validation in a requested validator, a documented intake procedure or an existing production workflow. Check the actual invariant at the point of risk. A native join constraint can express a required cardinality. A catch-all fallback can conceal errors outside that contract.

In an interactive session, skipping an assignment can leave an earlier result under the same name. When an upstream choice changes, rerun the dependent steps from their inputs and verify that the displayed result belongs to the new calculation. For a method that cannot be justified, explain the limitation and omit the dependent output. Reserve recover-and-continue behavior for a workflow that requires it and test both paths for stale results.

## Verify Analytical Equivalence After Edits

Stylistic changes can silently alter conclusions. **Confirm that every newly referenced data-frame field exists at the point of use and in the actual object**, not only in a different summarized object. In R, a missing field accessed with `$` may return `NULL` rather than immediately raising an error; for example `sum(NULL, na.rm = TRUE)` returns `0`, falsely appearing valid. Before claiming an unchanged analysis, compare the relevant aspects when feasible:

- Model formulas, estimator, arguments, ordered/categorical treatment, optimization or convergence settings.
- Data filtering, joins, row counts, variable definitions, missingness treatment, and factor/reference levels.
- Random seeds, stochastic estimation settings, simulation conditions and iteration order where material.
- Output values, **field names, their provenance and units/denominators**, table structure, and graphical encodings likely to have been affected. Preserve existing coverage/matching metrics when simplifying data-key diagnostics.

Use the least expensive sufficient method:

1. **Source inspection:** confirm scope and formulas; useful, but not proof of equal results.
2. **Parse/static inspection:** identify syntax defects; does not execute analysis.
3. **Live object inspection:** check known existing objects in their session; not proof of a clean run.
4. **Targeted execution:** run only the affected step when dependencies are available and permitted.
5. **Clean-session run:** establish that the documented source order reconstructs the analysis, when the deliverable requires it.
6. **Numerical comparison:** check actual results with stated tolerances and known stochastic variability when claiming equivalence.

When data are available and execution is allowed, compare the smallest old/new calculation on existing or clearly labeled synthetic fixture inputs. If results or reported fields diverge unexpectedly, do not present the edit as style-only. Without data, preserve the original expressions and report what was not verified.

Do not automatically execute expensive CFA/SEM models, bootstraps, long Monte Carlo studies, or heavy renders to validate a formatting-only edit. If a full rerun is necessary and cannot be done, state that limitation rather than asserting success. If the user has prohibited execution, do source-only checks.

## Intentional Repetition and Consistency

Repeated, individually editable blocks can drift. That is an **accepted trade-off**, not a reason to replace the whole analysis with a loop. Instead:

- Identify which settings are intentionally shared (e.g., dataset, confidence level) versus intentionally different (formula, items, annotations).
- Compare only settings that should be shared; flag ambiguities for the researcher without rewriting differences by assumption.
- When copying a block, update object names, section headings, references, captions, and directly relevant arguments together.
- Avoid silent reuse of a previous model object when a section claims to estimate a new model.

For recurrent projects, an **optional external audit script** could report duplicated names, unresolved objects, or discrepancies between a declared comparison table and model definitions. Such a tool must permit intentional divergence and clearly state what it cannot infer. It should be introduced only after real cases justify maintenance cost.

## Hooks and CI Are Not the Default

Do not install hooks, `pre-commit`, CI jobs, `lintr`, `styler`, schema contracts, or runtime wrappers merely to comply with this skill. They may be suitable for team-maintained or regularly rerun projects, but a Git hook cannot by itself establish the methodological correctness of several model specifications. For a requested recurring check, use a scoped, opt-in review outside the analysis. Formatting checks can flag layout. A count of `if` calls or objects used once cannot tell a scoring rule from a protective guard or an audit finding from a redundant extraction. Review those decisions in context and never discard a result on that evidence alone.

## Evidence Report

For any consequential edit, briefly distinguish:

- What was changed and what analytical choices were preserved.
- What was actually inspected or run, using which available environment.
- What remains unverified (missing data, unavailable live R session, prohibitively expensive run, or deliberate non-execution).
- Which explicit requirement or established workflow calls for any retained execution safeguard.
