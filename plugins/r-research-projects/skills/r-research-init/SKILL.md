---
name: r-research-init
description: Start an R study, update its brief or preferences, check skills and R packages for a planned analysis, or configure Core in project or personal instructions (AGENTS.md, CLAUDE.md, GEMINI.md). Skip routine analysis, debugging and planning alone.
---

# Start a research project

Go straight to the requested change. For Core activation alone, use the [instruction file guide](references/project-files.md#activate-core) and skip the study interview and brief. Installing the plugin makes it available. A reminder tells agents when to use it. For an analysis, use existing decisions and get on with it.

For study setup inspect the intended root, applicable instructions, existing brief, protocol and a few representative files. Check Git with `git rev-parse --show-toplevel` before choosing Git visibility. A visible `.git` entry can be an empty sandbox mount. Distinguish a parent repository, an ordinary folder and a failed check. Keep edits in the study root unless the user explicitly selects personal instructions for named clients.

## Offer one short path

Use the user's language. Keep a quick start to one screen. Lead with the next decision and defer instrument design, example analyses and tool menus until needed. Ask only what changes the next step. A single choice may suffice. Ask at most three short questions in total, including saving. Prioritize a missing goal or deliverable over details that can wait. Allow a free answer, skipping or "use defaults". Omit questions already answered.

When the working style is open, offer these four outcomes in plain language. Give one short line per choice. Leave out folder trees, generic checklists and software tutorials unless requested.

| Choice | What the person gets | Starting settings |
| --- | --- | --- |
| Guide me | Readable code, explanations at each step and a pause at meaningful decisions | tidyverse preferred, guided, show |
| Work efficiently | Concise results and decisions, with data.table for suitable in-memory work | data.table preferred, concise, show |
| Just the results | Findings, uncertainty and decisions in plain language. Keep the work reproducible behind the scenes | Set only `guidance: concise` and `code: hide`. Leave absent style and engine keys absent |
| Customize | Change any one choice or walk through the options | start from current settings |

Profiles fill gaps. Keep an existing table choice or engine unless the user specifically changes it. Skip profile table defaults for Arrow or DuckDB. Apply individual exceptions last and save only effective choices, never a profile label or a personal style blocked by a team requirement.

"Fast" may mean a short conversation. Clarify only if it matters. With no preference, preserve existing behavior and default to readable tidyverse table work. Never change an estimator, hide a limitation or decide a consequential unresolved question on the strength of a profile.

For customization or a concrete environment need, [offer the relevant choices](references/options.md). Allow direct changes in ordinary language at any time. For example, “Keep explaining each step, but use base R for tables in this study.” For an explicit reset, remove the chosen override and its dependent policy and explain what will apply instead.

## Choose where to apply R coding guidance

At kickoff include Core in the saving question, even in a preview. For example, “Use Core to write and check R code in this project? You can also choose all projects, keep current instructions or ask for Core manually.” Recommend project scope for team work.

Honor named clients first. Otherwise suggest the current one and let the user change it. Name the proposed file and any wider effect in the same question. Skip a separate client menu when the choice is clear. [Check what each client loads](references/project-files.md#choose-instruction-files) before changing instructions.

Respect prior choices. Saving a brief, selecting a profile or changing a preference alone leaves Core activation unchanged. Keep local-only setup local.

## Check what the plan needs

Once a method or deliverable is agreed, [check the relevant skills and R packages](references/options.md#check-the-next-analysis) before the first analysis. Do this even without a saved brief. On a return visit, use the existing plan and skip intake. Revisit only unresolved needs or changes in scope or environment. Skip this for a preference edit or Core activation alone.

If the method is still open, defer the check until that decision. In an agreed brief, keep one short pending action when useful, such as “Before fitting the agreed model, check the analysis tools.” Otherwise carry it in the next step. Keep machine inventories, permissions and personal paths out of shared files.

**If something is missing, end with one explicit installation question.** Include both the recommended plugin and required R packages when both are missing. Let the user choose both, either, neither or another destination. Name each purpose and scope. After approval, use `install.packages()` with package names alone in the normally configured R session. Preserve repository, binary and library defaults. Respect managed environments. This decision is separate from intake and saving files. Honor prior consent or refusal. For a status-only request, report the gaps and choices. Never substitute a calculation merely because a package is missing.

## Save the outcome

Separate team agreements from personal choices even in a preview. Propose a short shared `RESEARCH.md` linked from the chosen project instructions. Keep individual preferences such as “hide code for me” in `RESEARCH.local.md` unless explicitly agreed for the whole team. In Git, verify that the personal file is untracked and ignored before saving it.

Explain which files would change and who could see them. In Git offer **shared** for team decisions, **local only** or **skip saving**. Outside Git, offer ordinary project files without initializing Git. Bundle this choice with intake when possible. A request for advice or a preview alone leaves files untouched.

Before writing, [follow the file and update rules](references/project-files.md). Use confirmed choices. If scope remains unclear, show the proposed change and ask before writing. Offer to refine noisy or conflicting agent instructions separately. Never perform that cleanup implicitly.

Finish with what was saved and where, one meaningful open decision if any, and the next useful action. Continue any authorized work. For a substantive design decision use `r-analysis-planning` if available. For environment recovery or collaborator reruns use `r-research-project-handoff` if available. Neither requires onboarding.
