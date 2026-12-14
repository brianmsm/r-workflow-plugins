---
name: r-research-init
description: Start or organize an R research project, choose how to collaborate, or save or revise project preferences and a study brief. Use for explicit setup or clear kickoff intent. Skip for a concrete analysis, debugging, planning alone or a routine continuation.
---

# Start a research project

Inspect the intended project root, applicable instructions, existing brief, protocol and a few representative files first. Check Git with `git rev-parse --show-toplevel` before claiming the study is in a repository or choosing Git visibility. A visible `.git` entry can be an empty sandbox mount. Distinguish a parent repository, an ordinary folder and a failed check. Keep edits in the study root.

A request to change one preference goes straight to that change. When the request is just to do an analysis, use existing decisions and get on with it.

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

## Save the outcome

Separate team agreements from personal choices even in a preview. Propose a short shared `RESEARCH.md` and one pointer in `AGENTS.md` for team decisions. Keep individual preferences such as “hide code for me” in `RESEARCH.local.md` unless explicitly agreed for the whole team. In Git, verify that the personal file is untracked and ignored before saving it.

Explain which files would change and who could see them. In Git offer **shared** for team decisions, **local only** or **skip saving**. Outside Git, offer ordinary project files without initializing Git. Bundle this choice with intake when possible. A request for advice or a preview alone leaves files untouched.

Before writing, [follow the file and update rules](references/project-files.md). Use confirmed choices. If scope remains unclear, show the proposed change and ask before writing. Offer to refine noisy or conflicting agent instructions separately. Never perform that cleanup implicitly.

Finish with what was saved and where, one meaningful open decision if any, and the next useful action. Continue any authorized work. For a substantive design decision use `r-analysis-planning` if available. For environment recovery or collaborator reruns use `r-research-project-handoff` if available. Neither requires onboarding.
