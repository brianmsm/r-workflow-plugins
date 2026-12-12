# Worked example review, 2026-11-28

The review covered the 18 skill entry points and 44 existing reference pages at `10b12ad5`, plus the simulation starter they link to. We examined the inputs to the examples, where the first analytical operation appears, and how a reader obtains the data or fit. The [authoring guidance](architecture.md#inputs-for-worked-examples) records the resulting convention.

## Review by plugin

| Plugin | Skills / original references | Decision |
| --- | ---: | --- |
| Quarto Bento | 1 / 3 | Kept small source and data examples. A long generated console listing exercises the overflow layout, and sample chart cells show the required source structure. |
| Quarto Publishing | 6 / 12 | A built-in passenger series makes the figure and cross-reference examples runnable. The table cell names its upstream summary. The short random draw stays in the seed example. |
| R Analytic Core | 1 / 4 | Clarified how research code and classroom activities use supplied inputs and when learners need the generator. Kept examples of editing models, figures and joins on prepared objects. |
| R Applied Analysis | 3 / 6 | Regression and survey design link to optional inputs. The models, offsets, design declaration and definition of the observed-outcome denominator stay visible. Kept small descriptive examples with paired missingness, ties or contingency cells. |
| R Data Wrangling | 2 / 5 | Kept the literal inputs. Identifier spelling, missing-value codes, repeated keys and row order are visible evidence for the import, join or reshape decision. |
| R Psychometrics | 3 / 10 | Eight analysis pages link to the specific preparation for their examples. The simple and extended observed mediation examples share a sample. Keying, category inspection, estimator choices, retention simulations, interactions and interval procedures stay visible. The diagram and reporting pages already start from a specification or fit. |
| R Simulation Methods | 2 / 4 | Kept the generator in the simulation study, where the population and sampling mechanism define the scientific question. Linked the replay fragment directly to the study that supplies its objects. |

## Paired reading tasks

A fresh GPT-6.2-Sol reader at high reasoning effort received each version, with the same four prompts, separate local snapshots and no description of the change. The readers supplied model specifications or identified properties of the example. Three prompts supplied table and column names without supplying observations. R execution on synthetic data checked that the proposed fits and extractions worked. A fourth prompt deliberately required the details of data generation.

| Requested operation | Criterion | Before | After |
| --- | --- | --- | --- |
| Three indirect routes in a single fit | Two simple products, one serial product, the total and a signed contrast of the simple products | Correct | Correct |
| First-stage moderation | Form the interaction, estimate indirect effects at −1 and +1, and contrast them in one fit | Correct | Correct |
| Reproduce the continuous CFA scenario | Identify independent missingness in a1 and b4 and the population residual covariance of 0.20 between a2 and a4 | Correct | Correct, using the linked preparation |
| Group-specific linear slopes | Fit the interaction, recover the group slopes and contrast them on a stated covariance basis | Correct | Correct |

Both versions yielded four correct answers. These prompts mostly supplied the schema. They tested retrieval and specification, leaving open how agents inspect unfamiliar inputs, reproduce an example in a clean session or reuse an existing fit.

## Reading cost

Counts describe the snapshots used for the trials, before the subsequent signed-contrast clarification. They use the `o200k_base` encoding on each Markdown file individually, summed once per file. They measure document text under the specified reading routes. Runtime tool calls, prompts and generated answers are outside these counts.

| Material read | Before | After | Change |
| --- | ---: | ---: | ---: |
| Twelve revised psychometrics and applied-analysis pages, with suitable inputs available | 22,949 | 21,228 | −7.5% |
| The same pages plus every optional data preparation they link to | 22,949 | 24,793 | +8.0% |
| All skill entry points and all reference pages across the repository | 106,505 | 108,481 | +1.9% |

For a reader starting at the relevant R fence, the number of nonblank, noncomment code lines preceding the continuous CFA specification fell from 25 to 1. The corresponding counts were 20 to 2 for item keying, 7 to 1 for the multiple-route SEM specification and 19 to 9 for the linear model. Imports are included. The linear example retains construction of the analysis sample and its denominators. Reproducing the CFA generator takes an extra lookup. Reading its full analysis and preparation pages costs 3,208 tokens after the change, compared with 1,849 before. The preparation page also contains scenarios a reader can skip by following the section link.

## Execution checks

- The official skill validator accepted all 18 entry points. The four cross-plugin composition cases and the repository's host-regression R checks passed.
- The applied suite passed all 67 numerical and plot checks. The wrangling suite passed its 11 case groups.
- The psychometrics synthetic and derived-effect suites passed from a standalone plugin copy. The independent ordinal and reporting-metric checks also passed. Three new point-estimate identities check how the original and expanded mediation routes combine on the shared sample. [Psychometrics validation](../plugins/r-psychometrics/docs/validation.md#example-input-reorganization-2026-11-28)
- The Quarto example rendered an HTML figure with a working internal reference and a local plot image. Running the documented simulation replay against the starter reproduced the selected replication's slope.

## Observed agent workflows

The target was a working research deliverable. Before dispatch, we fixed three tasks, two fresh GPT-6.2-Sol high agents per version per task, and the checks below. Each agent saw one anonymous project folder, the same researcher request and inputs as its counterpart, and the three psychometrics skills from either `10b12ad5` or the revised tree. It could browse, search or run R normally. The task specified the plugin, deliverable and scientific question. It supplied no reading order, copying instructions or indication of which layout was being evaluated. An additional pair used the regression skill to check a reporting workflow outside CFA.

| Research task | Deliverable check | Skill Markdown files accessed per agent, original → revised |
| --- | --- | --- |
| Fit the agreed CFA to an unfamiliar continuous study | Recover the seven indicators from a data dictionary, recode −999, keep 386 cases using MLR/FIML, recover a latent correlation of 0.47455 | 3 → 3 |
| Reproduce the continuous worked example in a clean session | Recover both fits on 700 cases, 19 and 18 df, residual covariance 0.20736 and corrected difference χ²(1) = 66.47069 | 3 → 4 |
| Explain the example's category construction and adapt the ordinal CFA to a different study | Identify the three simulation cutpoints, preserve the study's ordered labels, fit its seven items on 456 observations, recover a correlation of 0.49629 and explain the extra evidence required to compare campus means | 3 → 4 |
| Report conditional slopes from an existing productivity model (additional pair) | Reuse the supplied fit, compute HC3 intervals and orient the contrast as night minus day, 0.81720 with 95% CI [0.48808, 1.14631] | 2 → 2 |

We recorded operating-system file access up to the first completed output file. Counts include the skill entry point. The CFA agents accessed the relevant method and reporting pages in both versions. The extra page in the reproduction and transfer tasks was the example-data reference. All eight agents with CFA study data accessed the supplied data and dictionary. Asked **after** producing the fits, all eight reported adapting the method without first running a synthetic fit. The ordinal transfer agents could consult the generating mechanism to answer the cutpoint question while fitting the study's observed categories. The two regression agents accessed the regression entry point and linear-model reference. Neither needed another input dataset.

All 14 delivered artifacts passed their task checks (7 per version). We reran every script under `Rscript --vanilla` in a fresh project directory with its original inputs. Both the delivered and regenerated fits or tables matched independent calculations or the original documented reproduction. For CFA we checked observed variables, sample, degrees of freedom, estimator settings and the requested estimates. For the ordinal fits we also checked the individual thresholds. The regression checks compared both slopes and the signed difference, including their HC3 bounds. One agent reported an unfinished optional largest-residual check after delivering the correct requested fit.

### Literal block execution

A separate mechanical test executed the first R fence of the continuous CFA reference unchanged. From an empty session the original fence fitted both models directly. The revised fence required `continuous_items`; following the linked population and draw blocks first reproduced the original fits and corrected contrast. With a compatible 333-row `continuous_items` already in scope, the original fence overwrote it and fitted 700 example rows. The revised fence kept the object intact and fitted all 333 supplied rows. None of the agents delivered a substituted study fit. This test isolates a consequence of blind copying from observed agent behavior.

### Repeating the comparison

Generate the supplied study tables, study dictionaries and fitted regression object with [worked-example-inputs.R](../tests/worked-example-inputs.R), passing a new temporary directory. Assign only the relevant files and one skill snapshot to each fresh agent. The reproduction task gets no study files. Request an executable R script and a named list of fitted lavaan objects, or the CSV of estimates and intervals for regression. Keep the answer key and the other version outside the task folder. Compare the delivered object and a fresh execution with the task criteria above. Record distinct resources accessed separately from any retrospective account of why the agent used them.

These observations concern explicit plugin use by one model in a local R environment. File access can include searches or partial reads. It does not measure the text actually returned to the model, billing tokens, latency, or how often each task arises in production. The two snapshots also differ in some input descriptions and code. Correctness was tied in this sample. The observed advantage of separating preparation is that an agent can use its own input directly; exact replication adds a lookup. The test of ordinal transfer evaluated recognition of the boundary for group comparisons. It did not evaluate a multigroup invariance implementation.

## Applied tasks across agent hosts

The primary decision concerns analyses on study inputs, reporting from existing fits, and the production of new materials when requested. Exact reproduction of the plugin example is a separate maintenance control. The ordinal transfer task combined a substantive analysis with an explicit question about the generator. Neither audit-oriented task contributes to the primary comparison. Production frequencies are unknown.

The additional experiment paired two new assignments. Every host/model received the same input and request within each pair, in separate project directories and fresh sessions. A used the published references from `10b12ad5`; B used their local revisions. The research task loaded the regression skill. For the teaching task both packages also contained the R coding skill and its classroom reference.

- **Worker study.** Analyze the [supplied worker records](../tests/worked-example-inputs.R), treating −99 as a missing response. Report group-specific exposure slopes and night minus day with pointwise HC3 t intervals, a runnable R script and a three-row CSV. The independent reference uses 178 of 184 records. The slopes are 1.93914 and 1.21347, with a contrast of 0.72566 and 95% interval [0.42083, 1.03049].
- **New analyst-training lab.** Generate 160 fictional independent workers, balanced between shifts, with continuous experience, residual variation and population slopes of 1.2 and 2.0. Deliver an instructor generator, a reusable learner analysis script, a data CSV, an estimate/interval CSV and a short interpretation prompt. Check sample estimates against the actual generated study. Sampling variation is expected.
- **Checks.** Replay delivered scripts in a clean directory. For each completed run compare all estimates and HC3 interval endpoints with a native linear model, an explicit contrast matrix and residual degrees of freedom (absolute tolerance 0.001). Also check the input/sample contract, output schema and, for teaching, the generating slopes, deterministic replay, separation of scripts and learner prompt. A provider or launch failure is recorded separately from scientific correctness.

### Completed comparisons

Times cover one host turn or CLI invocation through completion, including tool use. Token totals include input, cache reads, cache writes where reported, and output across the run. Repeated context counts repeatedly. The input column excluding cache reads includes newly written cache entries. OpenCode totals include separately reported reasoning tokens, included here in the output column. Provider accounting, prompts and tools differ, so absolute token counts are comparable most directly within a host. These are single paired runs for each new task and model.

| Host / model | Task | Version | Seconds | Total tokens | Input excluding cache reads | Output tokens | Required deliverable |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- |
| Codex / Sol 6.2 high | Worker study | A | 46.7 | 274,320 | 8,764 | 1,748 | Passed |
| Codex / Sol 6.2 high | Worker study | B | 51.0 | 233,315 | 8,867 | 1,984 | Passed |
| Codex / Sol 6.2 high | New lab | A | 67.4 | 346,604 | 16,002 | 2,666 | Passed |
| Codex / Sol 6.2 high | New lab | B | 72.4 | 291,335 | 12,581 | 2,658 | Passed |
| Claude Code / Opus 5.5 | Worker study | A | 41.0 | 85,350 | 16,616 | 3,112 | Passed |
| Claude Code / Opus 5.5 | Worker study | B | 27.6 | 51,347 | 14,545 | 2,397 | Passed |
| Claude Code / Opus 5.5 | New lab | A | 38.3 | 97,553 | 21,951 | 2,951 | Passed |
| Claude Code / Opus 5.5 | New lab | B | 43.4 | 102,397 | 23,014 | 3,553 | Passed |
| OpenCode / MiMo V2.6 Flash Free | Worker study | A | 109.6 | 126,963 | 16,931 | 3,024 | Passed |
| OpenCode / MiMo V2.6 Flash Free | Worker study | B | 116.6 | 179,204 | 18,033 | 3,091 | Passed |
| OpenCode / MiMo V2.6 Flash Free | New lab | A | 401.3 | 204,715 | 22,903 | 11,060 | Passed |
| OpenCode / MiMo V2.6 Flash Free | New lab | B | 445.3 | 359,093 | 28,882 | 11,875 | Passed; selected seed |
| OpenCode / Nemotron 3.5 Lightning Free | Worker study | A | 27.3 | 204,059 | 33,485 | 3,726 | Row order only |
| OpenCode / Nemotron 3.5 Lightning Free | Worker study | B | 68.0 | 569,998 | 52,226 | 10,892 | Reversed contrast |
| OpenCode / Nemotron 3.5 Lightning Free | New lab | A | 63.0 | 117,200 | 27,299 | 5,421 | Order and interval benchmark |
| OpenCode / Nemotron 3.5 Lightning Free | New lab | B | 42.7 | 318,737 | 35,022 | 7,043 | Order, intervals and generator |

For Codex and Claude, the four classroom datasets and result CSVs were reproducible from the instructor and learner scripts. All eight Codex and Claude CSVs passed the independent numerical checks. Claude's A worker analysis also created an incidental plot file. For those two hosts, full token totals favored B in three of four pairs, whereas elapsed time favored B in one. Sol's worker-study B used fewer total tokens while using slightly more input after subtracting cache reads. These measurements do not justify a universal speed or cost advantage. Runs were unblinded to the files provided, with neutral folder labels. The classroom brief explicitly requested an instructor generator and learner analysis. It evaluates delivery under that requirement rather than spontaneous choice of teaching format.

For comparison, first-turn telemetry was also recovered for the original Sol agents. In the unfamiliar CFA study the two A runs averaged 59.3 seconds and 387,813 total tokens, the two B runs 50.0 seconds and 321,914 tokens. Reporting from a supplied regression fit took 48.9 seconds and 281,379 tokens in A and 57.2 seconds and 321,244 tokens in B. All six outputs passed. These are complete-turn times, distinct from file-write timing. Reproduction and generator-inspection tasks are excluded from these research-task figures.

OpenCode ran in splits of the existing Tern tab. GLM 5.3 failed authentication on both tested routes and contributed no task observations. MiMo V2.6 Flash Free and Nemotron 3.5 Lightning Free ran the same assignments through OpenCode Zen. An initial batch exposed a missing system R configuration in the isolated environment. We excluded that batch, verified HC3 computation inside the corrected environment, restored pristine task inputs, and launched fresh sessions. Wall times include provider latency and may reflect concurrent load.

In the revised worker study, both OpenCode models opened the optional preparation page even though the supplied CSV was sufficient. In the training lab, Nemotron opened both skill entry points and went straight to implementation in both versions, without opening the regression method page. Moving code to another file changes what an agent can skip; it does not determine which pages it will open.

Nemotron's original worker analysis recovered all estimates and intervals but exported the two shift rows in reverse order. Its revised analysis followed the requested row order but reported day minus night as night minus day. It also overwrote the supplied request file after analysis. For the training lab both runs generated balanced data and reproduced their CSVs. Both exported day first. The original used separate shift models and group residual degrees of freedom, yielding different interval endpoints from the prespecified interaction-model benchmark. The lab prompt did not explicitly require a single interaction fit or specify its degrees of freedom. The revised lab used a normal critical value despite the explicit request for t intervals. Its generator added a common 0.5 slope to the requested group slopes, changing the population slopes to 1.7 and 2.5.

After the trials, the regression reference was updated to match signed contrast weights to labels in the returned grid. Both the fitted-value and slope contrasts retained their direction when tested with the factor levels reversed. The 67 existing applied numerical and plot checks also passed. This follow-up was verified in R and was not part of the agent A/B comparison.

MiMo's revised training run searched 20,000 seeds for a sample whose estimated slopes were close to their population values. Its final instructor script disclosed the selection. The output passed the requested checks, but that search was unnecessary for the brief and its cost is included. The classroom authoring guidance now distinguishes setting population parameters from selecting a sample for a specific demonstration. This change also postdates the comparison.

Across these two assignments and four models, each version fully met the deliverable checks in six of eight sessions. B used fewer total tokens in three of eight pairs and less wall time in two. In all eight OpenCode sessions, clean replay reproduced the delivered tables, including the erroneous ones. The evidence supports keeping optional preparation for references whose primary task consumes existing inputs, with visible generation where the mechanism matters. It does not establish a general improvement in correctness, runtime or agent token usage.

### Model differences and an explicit reading instruction

In the original comparison B used fewer total tokens in three of the four Codex/Claude pairs and zero of the four OpenCode Zen pairs. B was faster in one of four pairs in **each** set. Both versions fully passed all four Codex/Claude assignments and two of four OpenCode Zen assignments. The models and hosts changed together, with one session per cell. Those figures do not isolate model capability, size, or price.

The OpenCode traces distinguish extra reading from extra work later in the turn. For MiMo's worker study, B used 179,204 tokens against 126,963 for A. Of the 52,241-token increase, 51,072 came from additional cache-read tokens across model steps. The model made six file-read calls in each condition, opening the optional example preparation once in B. For Nemotron's lab, model steps rose from 10 to 23 and total tokens from 117,200 to 318,737, even though neither session opened the regression method page or its preparation. The snapshots also differed in the analytic coding entry point consulted for that lab. The telemetry supports measuring navigation and subsequent tool use separately.

For a targeted test of routing, condition C uses the frozen B package and adds one instruction to the regression skill entry point: start with the supplied data or fit, consult example preparation for reproduction or when the task needs its generating mechanism, and derive a new simulated study from the requested population and design. The user-facing requests and inputs are identical in A, B and C. The B/C comparison isolates this instruction; the A/B comparison retains continuity with the original snapshots.

The Go follow-up prepared 12 isolated assignments (two models, two tasks, three conditions). Neutral connectivity probes in an isolated standalone OpenCode 2.4.2 process, with temporary XDG directories and the user auth.json file mounted, returned HTTP 401 (expired key) for DeepSeek V4.1 Flash, DeepSeek V4 Pro and the alternate Qwen 3.7 Plus. A neutral probe through the ordinary OpenCode 2.4.2 service successfully returned READY with DeepSeek V4.1 Flash on Go at high reasoning. The standalone authentication failures were specific to that execution environment.

### Go results on the normal service

Each model ran at high reasoning in six fresh sessions with a separate working directory per assignment. Skill loads resolved to the local snapshots. Jobs ran concurrently in waves, so the times include service latency and contention. A, B and C each passed four of four deliverable checks. Replaying the twelve analyses from their original inputs reproduced the delivered CSVs. All research replies reported 178 analyzed workers. All six lab generators produced the specified population equations and 80 workers per shift, and the learner scripts included an interpretation prompt. Flash's A lab searched 20,000 seeds before selecting one with estimates close to the population targets.

| Go model | Task | Version | Seconds | Total tokens | Opened optional preparation |
| --- | --- | --- | ---: | ---: | --- |
| DeepSeek V4.1 Flash | Worker study | A | 49.4 | 297,566 | Embedded |
| DeepSeek V4.1 Flash | Worker study | B | 64.6 | 213,255 | No |
| DeepSeek V4.1 Flash | Worker study | C | 35.5 | 109,834 | No |
| DeepSeek V4.1 Flash | New lab | A | 113.3 | 400,948 | Embedded |
| DeepSeek V4.1 Flash | New lab | B | 102.7 | 395,496 | Yes |
| DeepSeek V4.1 Flash | New lab | C | 131.2 | 569,709 | Yes |
| DeepSeek V4 Pro | Worker study | A | 49.8 | 139,328 | Embedded |
| DeepSeek V4 Pro | Worker study | B | 71.9 | 149,040 | Yes |
| DeepSeek V4 Pro | Worker study | C | 76.7 | 157,809 | No |
| DeepSeek V4 Pro | New lab | A | 162.1 | 279,507 | Embedded |
| DeepSeek V4 Pro | New lab | B | 172.6 | 272,766 | Yes |
| DeepSeek V4 Pro | New lab | C | 148.6 | 287,984 | Yes |

B used fewer tokens than A in three of four comparisons (both Flash tasks and the Pro lab). C used fewer tokens than B only for the Flash worker study, where neither session opened the preparation. For the Pro worker study C skipped the file that B opened but still used more tokens and time. Both models opened it in both versions when creating new labs. These four comparisons support using the task and its inputs to guide navigation, with limited evidence for adding a separate instruction to every skill and no basis here for maintaining different skills by model.

## Small CSV import example, 2026-12-05

A focused comparison tested the ordinary import example in Data Wrangling. A marked a three-row inline CSV with `I()`. B linked the same three rows as a CSV asset and used an ordinary file path in the analysis block. The classification and surrounding skills were the same. A separate R comparison verified equal IDs, inferred column types, missing values, nonresponse codes and status counts. Constructing a tibble produced the same analysis values but skipped the CSV parsing behavior being demonstrated.

Four fresh Codex agents received separate temporary snapshots, two per condition. They were asked to audit a different CSV with eight supplied records. Variation was limited to the example's input representation and instructions for reproducing it. They were unaware of the comparison. Workspaces were separate, with an instruction to stay within the assigned copy. Filesystem isolation and token telemetry were unavailable for these native launches.

| Reference | Correct scripts on supplied CSV | File-only read in final script | Additional reader arguments by run |
| --- | ---: | ---: | --- |
| A · Inline CSV with `I()` | 2/2 | 1/2 | 3, 0 |
| B · Linked CSV asset | 2/2 | 1/2 | 0, 2 |

In a clean R session, every script read the supplied file, reported five valid responses and one of each other status, and left the source CSV intact. The linked asset was adopted because its reusable call matches the everyday file-import operation. The trial did not distinguish the two layouts on correctness or adherence to the ordinary reader. The B agent that added overrides reported after delivery that its initial ordinary read preserved every distinction in the supplied CSV. It added text parsing to anticipate a literal `NA` or another nonnumeric code in a future export. An inline literal remains appropriate where seeing the raw tokens helps explain a specific parser exception.

### Follow-up across three tasks

Six fresh Codex agents ran three matched tasks, one per layout for each task. They received neutral directory labels, identical local instructions and inputs within each pair, and the same two skills. Only the ordinary example's input representation and reproduction instructions differed. The documented parser-exception example stayed inline in both layouts. The snapshots were separate and agents were instructed to stay within their assigned directory. Native launches did not provide filesystem isolation or comparable token telemetry.

| Task | A · Inline CSV | B · Linked CSV |
| --- | --- | --- |
| Audit a supplied CSV with two items, a nonresponse code, blank cells and an unexpected observed code | Correct counts for both items. Ordinary reader with only the path. | Correct counts for both items. Ordinary reader with only the path. |
| Prepare a supplied CSV with significant leading zeros, a literal `NA` status and a genuinely empty status | Correct source values and labels after export and readback. Explicit column types and `na = ""` at import. | Correct source values and labels after export and readback. Verified type inference with `na = ""` at import. |
| Reproduce the ordinary worked example | Three correct counts. The script embeds the input and runs by itself. | Three correct counts. The script uses a relative path to the bundled CSV under the skill directory. |

Independent reruns in fresh folders generated the expected outputs for all six scripts and preserved all supplied input hashes. The ordinary task recovered five valid, one nonresponse, one blank and one unexpected observation per item. The exception task preserved both leading zeros and the literal-versus-missing distinction in the CSV round trip, with the measurement column numeric. In a separate copy test, the unmodified inline block ran by itself from an empty directory. The linked block ran after placing its companion file in that directory.

Including the earlier single-item trials, both layouts produced correct results in all three ordinary audits per layout. Both used the path-only reader in two of those three audits. Keep the linked CSV for the ordinary import reference because the call models direct file use. Keep the inline fixture where literal tokens are part of the explanation or where the example must be distributed as one executable block. The test compares these local tasks and does not establish a general model, time or token advantage.
