# Proportionate Verification and External Guardrails

Read when checking live R objects, editing potentially consequential statistical code, reviewing joins/inputs, or deciding whether checks belong in the analysis source. The aim is **evidence-based verification without permanent defensive scaffolding for every possibility**.

## Read results through the public interface

When a calculation looks routine but no function is obvious, check the installed version's help index and the **method** for the object. In a separate inspection session, load the package, inspect `class(fit)`, then consult [methods](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/methods.html) for the relevant class or generic. For S3 look for help such as `help("predict.rma", package = "metafor")`, including inherited methods. For S4 use `showMethods("plot", classes = class(fit))` where applicable and read the class or method help. Call the generic as documented. Verify what it prints, draws and returns before composing another step.

Compare the target, units, reference, denominator, missingness, uncertainty and weighting with the requested analysis. When replacing an existing formula, test boundaries within its intended scope. If the task requires changing behavior, prefer a supported argument, constructor, update or refit. Only edit a documented configuration object or use a documented replacement method as intended. A successful assignment to a fitted object's field does not recompute related results.

1. Name the quantity, units and model or data subset. Check the installed class and its documented methods. Use `coef()`, `vcov()`, `confint()`, `nobs()`, `fitted()`, `residuals()` or `predict()` where their definitions match. A method can change the scale or condition on random effects. Check the result against the intended quantity.
2. Use package-specific accessors when needed. For a fitted lavaan model, [lavInspect](https://lavaan.ugent.be/tutorial/inspect.html) can check convergence. For a mixed model, [lme4 methods](https://lme4.github.io/lme4/reference/merMod-class.html) distinguish fixed effects, random effects and variance components. `isSingular()` answers a boundary question, not an optimizer question. For ggplot2 use the documented [layer helpers](https://ggplot2.tidyverse.org/reference/ggplot_build.html) in tests.
3. Distinguish a public contract from a structure discovered with `str()`. Avoid `@`, `slot()`, `:::`, unclassing, parsing a printed summary or walking through undocumented fields to retrieve results. A named slot can change too. Access named columns of documented tables directly. Index by position only when position defines the task, such as the first imputation or a particular plotted layer. Check term, group, contrast and interval labels when extracting an estimate.
4. If no supported accessor exists, use a documented returned component, inspect the supported display or state what remains unavailable. Do not silently substitute a different statistic. A package maintainer implementing an accessor for their own class or investigating a version-specific defect may need to inspect representation. Isolate that investigation, identify the version and test the public behavior.

## Review the final file

From the skill directory, run the following outside the deliverable with actual paths. The checker uses only standard R, parses each file independently and never sources or edits it.

```sh
Rscript --vanilla scripts/review-script.R "/path/to/analysis.R"
```

By default, the checker searches upward from each script through the nearest Git, `.Rproj` or `_quarto.yml` boundary. The nearest `RESEARCH.md` in that range selects the root. If absent, the nearest `RESEARCH.local.md` can identify a local-only study inside a larger project. Pass `--project=DIR` to select the study root directly when projects overlap.

The checker reads only the two research notes at the selected root. It uses the exact fenced settings described in [table idiom](research-first-coding-style.md#choose-the-table-idiom) and skips code examples and HTML comment blocks. Malformed or duplicate recognized settings are errors. A local conflict with a shared requirement produces a message and the shared settings apply.

The checker flags `data.frame()` candidates in tidyverse mode. A project `table-style` of `base`, `data.table` or `neutral` selects neutral mode. With no declared style it defaults to tidyverse. For an explicit task or existing file that needs a different mode, use `--style=neutral` for base R, `data.table` or mixed code, or `--style=tidyverse` for tidyverse. With no declared style, a neutral override prompts a check of the reason. A draft written in base R is not itself a reason. An explicit checker mode takes precedence and reports any disagreement with the project's checker mode. Other checks run in both modes. Resolve the intended style before using an override, and inspect API type and semantics before replacing a table constructor.

- Exit 0 means no detected issues. For exit 1, correct avoidable findings and rerun on the final files. Account for each retained finding in the handoff, grouping repeated instances by file and reason. A generic note about formatting is insufficient. Exit 2 means the review failed. Fix the invocation, settings or syntax and retry. If the checker is unavailable, review manually and disclose the gap.
- Move routine top-level display wrappers, interactive gates and convergence checks out of the handoff. Retain diagnostics requested or needed to explain an observed problem. Review inline pipes, code past column 80 and dense single-line verbs. A flag invites judgment, never a change to the analysis just to clear it.
- Inspect standalone `loggedEvents` displays from `mice()`. Omit an empty log. Keep events that explain a change, limitation or requested diagnostic. Check direct `data.frame()` constructors against the intended table semantics, including row names, subsetting and downstream methods.
- A `device` finding marks a top-level file device such as `pdf()` or `png()`. An adjacent identical `plot()` or `forest()` before and inside the device gets one `plot` finding instead. Check the destination against the brief. For console use keep the direct draw and remove the unrequested device, its close and any duplicate draw. For a required file retain the export. Review other writers such as `ggsave()` and nested calls manually. Never assign a base plot to reuse it as a ggplot.
- This pass targets interactive scripts. Keep it out of package sources, tests, documents and production workflows. It cannot verify results or enforce decisions in a host that skips the skill.

## Check bindings in a fresh process

The static checker only parses text. The separate binding probe **loads packages**, which can run startup code. Inspect the setup first. Use trusted installed packages and the intended library paths. Run one fresh process per independent script, outside the user's session. Do not source the helper into an analysis.

```sh
Rscript --vanilla scripts/review-bindings.R "/path/to/analysis.R"
```

The probe parses the file without running the analysis. It reproduces literal top-level `library()` calls in order, including simple startup-message wrappers and single-string `exclude` or `include.only`. It compares the first visible name with a loaded namespace's public export using `identical()`. For example, `dplyr` can re-export `tibble::tibble`, and `metafor` can attach `metadat`. The output names the provider at that point.

- **same** means a candidate for simplification. Verify in context, remove the redundant prefix and rerun the analysis and both checks.
- **different** means the bare name resolves differently. Keep the qualifier, for example `stats::filter()` after attaching dplyr.
- **manual** means keep the qualifier pending verification. A matching search-path object cannot establish lookup inside a data mask or function. Check local assignments, conditional loads, exclusions, earlier files and project startup in the actual context.

Exit 1 calls for review of same or manual results. Exit 0 means no such candidates. Names absent from the simulated search path are normally silent. Exit 2 means incomplete verification, for example a missing package or parse error. Resolve the cause or report the gap. If setup is untrusted, dynamic or shared across files, review manually in the intended environment when authorized. Never remove a qualifier solely because a tool suggested it.

## Replay the unchanged script

Agent session only. For a trusted analytical script, use the intended working directory and a fresh R process. Set `path` to the script. Keep one session for continuous work. Replay a separately resumable stage on its own with its declared inputs and intended startup settings. This [source option](https://stat.ethz.ch/R-manual/R-devel/library/base/html/source.html) displays visible top-level results, including ggplots.

```r
preview <- tempfile(fileext = ".pdf")
pdf(preview)
tryCatch(source(path, print.eval = TRUE), finally = dev.off())
```

Check warnings, results and rendered pages. Confirm that each requested console plot appears once on the current device. A file device inside the script can divert it elsewhere. Test widgets, dialogs and existing interactive guards in their actual host.

For each required graphics file, verify the final script in a clean scratch copy with the intended inputs and output directories. Leave previous exports behind so they cannot mask a failed run.

1. Run the exact entry point the reader will use. Plain `source(path)` can leave a PDF empty when a plotting method returns a lattice or ggplot object. Keep explicit `print()` for objects that need it there, even if flagged. Base graphics that draw directly need no wrapper.
2. After devices close, open the fresh file. Check PDF page count against the expected plots, render each page and inspect the content, labels and clipping. For image files check each expected image. A successful exit, file size or page count alone cannot establish that the right plot was drawn.
3. Repeat after any final edit or regeneration. Deliver the inspected output. If rendering is unavailable, state which files and checks remain unverified.

Check applicability and warnings for `performance::icc()`, `parameters::model_parameters()` and `psymetrics::model_fit()`. A supported result with the intended definition is enough. Investigate an unexpected denominator, scale mismatch or warning at its source before considering independent arithmetic. Keep any such probe outside the analysis unless requested.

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

An example can verify the code without establishing a condition on the actual records. If a method can drop a component and still return an estimate, check the components on the eligible rows before reporting it under the original label. When the actual inputs are unavailable, preserve that one decision in the script or defer the estimate. A native error that already prevents the substitution needs no wrapper.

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
