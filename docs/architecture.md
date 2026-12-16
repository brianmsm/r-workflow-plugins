# Architecture

`r-workflow-plugins` is a monorepo of portable agent plugins for analytical, research, and publishing workflows, centered on R without forcing every domain-specific tool to be R-only. It is not an R package or an agent runtime.

## Responsibilities and Boundaries

- **Monorepo:** common catalog, repository policy, and documentation. It does not impose a shared runtime on all plugins.
- **Plugin:** unit of distribution, versioning, release, and independently usable workflow scope, stored under `plugins/<plugin-name>/`.
- **Skill:** unit of focused agent instruction and task activation, under `skills/<skill-name>/SKILL.md`. Its description should make its activation boundary clear.
- **Skill resources:** `references/` for detailed guidance, `scripts/` for justified deterministic helpers, `assets/` for genuinely reusable artifacts; omit unused directories.
- **Agent adapters:** runtime-specific manifests, marketplace entries, and optional skill UI metadata. Shared instructions should not be copied for each supported agent.

These are **responsibility boundaries, not a mandatory inheritance or dependency chain**. An agent can combine relevant skills from different plugins. Each plugin should still be usable on its own; a core plugin may help others, but should not become an installation prerequisite without a demonstrated need.

### Current and Planned Domain Separation

- `r-analytic-core`: how to work with analytical R code; not a replacement for statistical procedures.
- `r-data-wrangling`: preserve meanings while importing, typing, recoding, joining and reshaping research data; inferential missing-data strategies, scoring validity and sampling variances belong to method skills.
- `r-applied-analysis`: applied analysis decisions and workflows; specialized measurement models belong to `r-psychometrics`.
- `r-psychometrics`: measurement-oriented methods and diagnostics; reusable Monte Carlo infrastructure belongs to `r-simulation-methods`.
- `r-simulation-methods`: generating conditions/replications and evaluating operating characteristics, including psychometric simulations when a simulation is the principal task.
- `r-research-projects`: offer optional research setup, translate study questions into analysis plans and prepare reproducible handoffs. Engage for project-level work, leaving routine scripts interactive.
- `r-research-outputs`: create statistical figures and tables for an explicit deliverable. Analysis skills own statistics and uncertainty, publishing owns document integration.
- `r-meta-analysis`: synthesize study-level effects and address sampling dependence.
- `r-package-development`: R package engineering and maintenance, not general data analysis.
- `quarto-publishing`: Quarto authoring, reports, formats, projects, slides, rendering, and delivery. Its scientific presentation and pedagogical guidance can also be used directly with other authoring systems. The primary engine is detected from the actual project (R, Python, Julia, or prose-only), not assumed.
- `quarto-bento`: an independently distributed companion for the Quarto-Bento application: project identity, CLI/API/Studio operations, retained visual state, reviewed synchronization and recovery. Generic Quarto skills remain optional companions, not duplicates.
- `rmarkdown-workflows`: maintaining classic R Markdown projects and outputs; when converting them to Quarto, `quarto-publishing` owns the migration target.

The domain map is provisional; see [global roadmap](roadmap.md). The catalogs list twelve plugins with **independent tag-pinned versions**. `r-analytic-core` provides one core skill; `quarto-bento` provides one workflow skill with three operational references. Current versions and source refs belong in plugin manifests and marketplaces, not duplicated as release state throughout this document. The [source map](roadmap.md) lists the skills and catalog versions. Avoid creating further plugins before their boundaries and useful initial skills are reviewed.

## Current Cross-Plugin Authoring Decisions

These are **current conventions**, not a chronological decision log. Specific scientific methods and explicit project requirements override general style preferences.

### Project decisions and examples

An explicit kickoff can establish a [study brief and scoped preferences](../plugins/r-research-projects/skills/r-research-init/references/project-files.md). Ordinary analytical tasks can use those decisions without invoking setup. Project files are optional and cannot authorize external actions. Keep stable, non-obvious constraints for agents in their instruction file, with a pointer to the study decisions. Preserve the protocol as the scientific source of truth.

The setup skill can add a [short Core reminder](../plugins/r-research-projects/skills/r-research-init/references/project-files.md#activate-core) to project instructions or, by explicit choice, to personal instructions for selected clients. Keep this independent of the study brief and its settings. Core owns the coding guidance. Specialist skills remain usable independently. Setup requires no hooks and leaves existing activation behavior intact unless the user chooses a change.

Once the plan identifies an analysis or deliverable, setup [checks the next step's requirements](../plugins/r-research-projects/skills/r-research-init/references/options.md#check-the-next-analysis). Planning can leave this check pending for execution. Distinguish optional agent guidance from R packages needed to run the chosen method. Core also handles missing packages during ordinary analysis. Respect the active environment and request approval for uncovered installations. Keep machine checks and installation commands outside analytical scripts.

Use the explicit request within its scope, then required project style. Preserve an existing file's idiom for local edits. For new work follow preferred style, then established conventions, then readable tidyverse steps. Keep the table dialect, execution engine, storage format and visibility of code in a reply independent. Adapt examples at the data boundary. Verify row identity, missingness, grouping and the fitted sample before interpreting differences. Keep one canonical method example and put engine-specific exceptions in data preparation guidance.

### What belongs in a skill

Ask what an agent would do differently without the passage. Omit textbook definitions, field introductions and generic advice from both the main file and its references. In a reliability skill, for example, specify which responses enter the score, which cases enter the coefficient and what the result can support. Save introductory explanations for learner-facing deliverables.

Put the decision needed for the ordinary case in the owning `SKILL.md`. Include a short verified call when it prevents a likely mistake or illustrates a preferred method. If the choice of method matters, state the preference beside the example. Before cutting that instruction, test whether the example alone leads to the same choice.

If most uses would require the same reference, bring the shared step into the main file. Link to a variant or worked example when a decision remains open. For troubleshooting, keep the observable cue in the main file and the remedy in the reference. Check that mentioning a possible failure does not turn its remedy into the ordinary workflow. Remove a separate reference if it has no distinct use left.

Use practitioner feedback and field failures to identify gaps. Verify specialist guidance against primary sources and runnable examples where possible. Keep a passage when it resolves a consequential ambiguity, prevents a plausible mistake or encodes a project preference. If two passages serve the same decision, keep the clearest one at the point of use.

### Editing a skill

Read the skill and its linked material as a workflow. For each proposed change, name the decision the reader faces, the evidence available at that point and the mistake a different reading could cause. Use editorial judgment. A token budget, a similarity score or a list of repeated words cannot determine what to cut.

- **Omit** a statement when the remaining instruction leads to the same action. Identify the wording that supports that inference and try a case where it might fail.
- **Combine** passages that ask the same question under the same conditions. Keep distinct triggers visible. A model status check during verification and a diagnostic finding for the reader serve different purposes.
- **Move** a prerequisite ahead of the choice it changes. Leave specialized variants with the evidence needed to apply them. Make the link say when to follow it.
- **Keep or add** an exception when a plausible inference would change the result. For instance, a document that overrides one Quarto format may need to list the other intended formats too.

Preserve the reading path. Use a table for alternatives, steps for dependencies and a short example when it can replace explanation. Check whether a reader can find a decision and its exception without unpacking a dense paragraph. Record disputed cuts and counterexamples in review notes outside the shipped skill.

### Evaluating changes

When testing whether a skill or passage changes behavior, compare matched tasks with and without it in fresh workspaces. Hold inputs, model, effort and tool access fixed. Record the exact source snapshot and whether agents chose from a full catalog or received selected skills. Include smaller models when relevant.

Before tuning, separate development examples from unseen transfer cases. Freeze prompts, fixtures, expected outcomes and the scoring rules. Include tasks where the specialist guidance should stay inactive. Run all conditions on the same reserved cases after edits are frozen. Once a result informs an edit, move that case to development and reserve a fresh one. Repeat matched trials before generalizing.

Start with the goal and facts a user would supply. Compare spontaneous and named invocation separately from requests that prescribe a procedure. Verify numerical results, file selection and rendered artifacts independently. Use blind review for clarity and usefulness.

For surprising choices, freeze the delivery before a brief follow-up interview. Ask which requirement, observation or instruction supported the choice and what was precautionary. Compare the reply with actual reads, test inputs and delivered code. Treat the explanation as a hypothesis to test in fresh trials. Keep raw trials outside distributed plugins.

Give total line count no weight. Assess readability in the requested idiom, including when a tidyverse pipeline takes more lines than base R. Trace one record to its denominator and change one rule on a copy. Check that the intended outputs change and unrelated results remain stable. Remove duplicated decisions and unused scaffolding while preserving informative intermediate objects.

### Evaluating an editorial rewrite

For a substantial rewrite, three independent drafts from a short task description can reveal what an agent volunteers without the skill. Use fresh sessions without web, project files or prior examples. Compare decisions, including the conditions attached to each one. A recurring instruction is a candidate for an omission test. When a decision is missing, a separate question can probe whether the agent recognizes it with a cue. Check actual behavior on a fresh task before deciding what to keep.

Compare the current text and the rewrite with the same catalog. Hold references fixed unless moving content across files is the change under test. Add a skill-free control to test what the model already handles. Test the ordinary decision and a nearby case where the exception matters. Reject a cut that loses a consequential check. Verify whether an apparent saving simply moved work into extra searches, reference reads or retries.

Measure each completed task from request to handoff. Report elapsed time, model responses, tool calls and provider token usage separately. Distinguish cached input from new input and avoid counting reasoning twice. Treat the size of the edited file as a separate measure. Record unavailable metrics as missing.

Separate the one-time cost of writing and reviewing the change from the recurring cost of using it. Label estimates with the model, effort, rate source, tier and included work. Show task-level differences and include failed attempts in total spend per acceptable result. Report failures separately when no delivery passes. Check whether a single task, concurrency or cache reuse dominates the comparison. A clearer skill may be worth adopting even when it saves no tokens. Attribute a behavioral change to a particular edit only after testing that edit in isolation.

### Inputs for worked examples

For an existing analysis, identify the supplied data, design or fit. Describe the input assumptions that affect the result so the agent can check them against the project's objects and documentation. Preserve the project's data and scientific specification when adapting example code. For a standalone reproduction, give the agent an explicit local path from an empty session through data preparation to the target operation. A fragment can rely on a clearly identified prior step. When the example teaches ordinary file import, prefer a small linked file in the actual format. Use a short literal fixture when seeing the raw tokens in place helps explain a parsing exception.

Show data construction where the values or their generation explain the decision, such as a repeated join key, a missing response in a denominator or the population in a parameter-recovery study. Where the generator mainly supports reproduction, link directly to the relevant setup, including any prerequisite. An agent adapting an example can consult that setup to understand a coding or sampling assumption without rerunning it. Keep analytical operations such as constructing an interaction, declaring a survey design or resampling units visible at the point of use. Evaluate a change by running the resulting artifacts on the intended inputs and checking what agents actually consult. The [worked example review](worked-example-validation.md#observed-agent-workflows) records the trade-offs.

### R examples in skill references

Review examples as code an agent may copy into a research script. Lead with the smallest verified native call, familiar operations, and named, readable steps. Keep settings that protect a required result, data distinction, or execution policy and explain their purpose at first use. Put a meaningful transformation after import when the ordinary reader preserves the needed values and the separate step reads more clearly.

Identify the inputs and packages for reusable code. Put one-time inspection, equivalence checks, and troubleshooting in clearly labeled prose, a separate block, or the validation harness. Retain the diagnostic evidence behind a decision, finding or limitation. When its relevance depends on context, explain when to run it, what to inspect and what the result can change. A shorter example must still teach the checks needed to use the method responsibly. Give optional sensitivity analyses, reporting alternatives, and automated workflows their own entry point when they change what the reader is trying to do. Apply these conventions to R inside documentation and Quarto chunks while preserving options that are part of the demonstrated publishing behavior.

The analysis skill owns the estimand, supported extraction or transformation, and any class-specific display, including what its axes and intervals mean. Route to `r-research-visualization` or `r-statistical-tables` by name for shared presentation decisions and to the publishing workflow for document placement. Verify the return class before proposing ggplot layers. Keep the route optional and avoid copying specialist examples into presentation skills.

### Research, teaching and publishing

- **Interactive research R (`r-analytic-core`):** keep each model's formula, native fitting call and useful console output together so a researcher can edit or run a later model independently with clearly defined upstream objects. Repetition is intentional when models differ. Show the result directly with a native summary or a supported package display. Name a result when it will be used again or is worth reopening for inspection. Preserve existing substantive intermediates. Build a table for a requested product or an analytical question the existing output cannot answer. Do not turn exploratory scripts into unattended production pipelines.
- **Classroom R (the classroom reference):** build on those conventions but reduce incidental complexity further. Use short, clearly named stages, ordinary package functions, informative printed results and course-specific defaults. Put brief in-class exercises beside the guided model; use a separate, independently runnable practice script only for a genuinely dedicated practice/reinforcement block. Longer documentation and answer keys belong in companion materials when needed.
- **Verification versus deliverable:** validate code or fitted objects through temporary agent-side inspection, a connected R session or a scoped external `Rscript` run when permitted. A fresh `Rscript` process reconstructs its own state, not the learner's existing RStudio session. An interactive script targets the supplied inputs. Keep execution checks and numeric comparisons in the inspection session. Preserve substantive diagnostics, requested teaching examples and validation required by an explicit or established workflow. A resolved finding in one file does not create a policy for later files. Explain material estimation failures and limitations to the reader rather than dumping bare boolean checks.
- **Scientific slide communication:** calibrate depth to the **research contribution** (method-focused or application-focused), audience expertise and available speaking time, not to a rigid taxonomy of venues or slides-per-minute quotas. A communication block may progress across multiple slides without per-slide takeaway boxes; keep projected content large and readable and place spoken development in presenter notes. Use brief nominal, descriptive titles; reserve format mechanics and animation rules for their owning skills.

## Plugin Layout

Plugins live at `plugins/<plugin-name>/`. The currently implemented plugin includes:

```text
plugins/quarto-publishing/
├── .codex-plugin/plugin.json
├── .claude-plugin/plugin.json
├── skills/<skill-name>/SKILL.md
├── README.md
├── CHANGELOG.md
├── docs/architecture.md
└── docs/roadmap.md
```

Agent manifests and resources are added only for actually supported capabilities. Skill-level `agents/openai.yaml` and `references/` are present in the current plugin; `scripts/` or `assets/` require concrete uses, not empty scaffolds. See `AGENTS.md` and [naming conventions](naming-conventions.md).

Plugin-specific architecture documents describe an **intended mature scope**; plugin-specific roadmaps describe an **incremental path**. Neither should be confused with functionality that has already shipped. For the working example, see [`quarto-publishing` architecture](../plugins/quarto-publishing/docs/architecture.md) and its [roadmap](../plugins/quarto-publishing/docs/roadmap.md).

## Distribution and Release Boundaries

- Codex uses `.agents/plugins/marketplace.json`. Claude Code, Oh My Pi, GitHub Copilot CLI and Grok Build can use `.claude-plugin/marketplace.json`. Both catalogs pin each plugin to its own release tag.
- Each plugin includes Codex and Claude Code manifests. Antigravity CLI installs tagged GitHub subdirectories and uses a native `.antigravity-plugin/plugin.json` where present. It can convert the remaining Claude Code packages at installation.
- Pi reads `plugins/*/skills` through the root `package.json`. OpenCode also reads skill directories directly. A local checkout follows its own revision, including local edits.
- The [OpenCode HTTP catalog](release-process.md#opencode-skills-catalog) exports skill folders and their licenses from the tags agreed by both marketplaces. Its global skill IDs must be unique across plugins.
- Keep temporary development catalogs separate from public pins. Work on `main` and entries under `Unreleased` do not update a tag-pinned installation.

See [release process](release-process.md) and [agent setup](agent-setup.md) for operational details.

## Evolution Rules

Keep `SKILL.md` instruction-first; use references on demand. Prefer improving activation/handoff rules and testing actual tasks before adding routers, new skills, scripts, templates, or new host adapters. Maintain sanitized evidence of reusable lessons, and keep private/raw testing artifacts out of released plugins.
