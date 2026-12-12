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
- `r-package-development`: R package engineering and maintenance, not general data analysis.
- `quarto-publishing`: Quarto authoring, reports, formats, projects, slides, rendering, and delivery. Its scientific presentation and pedagogical guidance can also be used directly with other authoring systems. The primary engine is detected from the actual project (R, Python, Julia, or prose-only), not assumed.
- `quarto-bento`: an independently distributed companion for the Quarto-Bento application: project identity, CLI/API/Studio operations, retained visual state, reviewed synchronization and recovery. Generic Quarto skills remain optional companions, not duplicates.
- `rmarkdown-workflows`: maintaining classic R Markdown projects and outputs; when converting them to Quarto, `quarto-publishing` owns the migration target.

The domain map is provisional; see [global roadmap](roadmap.md). The catalogs list seven plugins with **independent tag-pinned versions**. `r-analytic-core` provides one core skill; `quarto-bento` provides one workflow skill with three operational references. Current versions and source refs belong in plugin manifests and marketplaces, not duplicated as release state throughout this document. Four research-methods plugins provide released first slices (ten skills total), with version-matched Codex, Claude and Antigravity adapters. `r-package-development` and `rmarkdown-workflows` remain unscaffolded candidates. Avoid creating further plugins before their boundaries and useful initial skills are reviewed.

## Current Cross-Plugin Authoring Decisions

These are **current conventions**, not a chronological decision log. Specific scientific methods and explicit project requirements override general style preferences.

### Inputs for worked examples

Skill references guide the agent producing a deliverable. Organize them around its next decision. The intended recipient of the analysis, report or script determines how that deliverable should be written. Apply classroom conventions when the task calls for learner-facing material.

For an existing analysis, identify the supplied data, design or fit. Describe the input assumptions that affect the result so the agent can check them against the project's objects and documentation. Preserve the project's data and scientific specification when adapting example code. For a standalone reproduction, give the agent an explicit local path from an empty session through data preparation to the target operation. A fragment can rely on a clearly identified prior step. When the example teaches ordinary file import, prefer a small linked file in the actual format. Use a short literal fixture when seeing the raw tokens in place helps explain a parsing exception.

Show data construction where the values or their generation explain the decision, such as a repeated join key, a missing response in a denominator or the population in a parameter-recovery study. Where the generator mainly supports reproduction, link directly to the relevant setup, including any prerequisite. An agent adapting an example can consult that setup to understand a coding or sampling assumption without rerunning it. Keep analytical operations such as constructing an interaction, declaring a survey design or resampling units visible at the point of use. Evaluate a change by running the resulting artifacts on the intended inputs and checking what agents actually consult. The [worked example review](worked-example-validation.md#observed-agent-workflows) records the trade-offs.

### R examples in skill references

Review examples as code an agent may copy into a research script. Lead with the smallest verified native call, familiar operations, and named, readable steps. Keep settings that protect a required result, data distinction, or execution policy and explain their purpose at first use. Put a meaningful transformation after import when the ordinary reader preserves the needed values and the separate step reads more clearly.

Identify the inputs and packages for reusable code. Put one-time inspection, equivalence checks, and troubleshooting in clearly labeled prose, a separate block, or the validation harness. Retain the diagnostic evidence behind a decision, finding or limitation. When its relevance depends on context, explain when to run it, what to inspect and what the result can change. A shorter example must still teach the checks needed to use the method responsibly. Give optional sensitivity analyses, reporting alternatives, and automated workflows their own entry point when they change what the reader is trying to do. Apply these conventions to R inside documentation and Quarto chunks while preserving options that are part of the demonstrated publishing behavior.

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

- Codex public marketplace: `.agents/plugins/marketplace.json`.
- Claude Code public marketplace: `.claude-plugin/marketplace.json`.
- Plugin-specific manifests: `.codex-plugin/plugin.json`, `.claude-plugin/plugin.json` and `.antigravity-plugin/plugin.json` where supported. Antigravity CLI can install a local directory extracted from a plugin-specific tag.
- Published plugin entries currently use Git subdirectory sources pinned to plugin-specific release tags (`<plugin-name>-v<semver>`).
- Working on `main` or updating a plugin's `Unreleased` changelog does **not** change what a tag-pinned install receives.
- Local development may use a temporary local-path marketplace; it must not replace the released catalog unintentionally.
- Gemini CLI can consume individual compatible skills; a native Gemini extension requires a dedicated `gemini-extension.json` adapter that is not yet included.

See [release process](release-process.md) and [agent setup](agent-setup.md) for operational details.

## Evolution Rules

Keep `SKILL.md` instruction-first; use references on demand. Prefer improving activation/handoff rules and testing actual tasks before adding routers, new skills, scripts, templates, or new host adapters. Maintain sanitized evidence of reusable lessons, and keep private/raw testing artifacts out of released plugins.
