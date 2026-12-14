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
| Work efficiently | Concise code, results and decisions, without a running commentary | data.table preferred for suitable in-memory tables, concise, show |
| Just the results | Findings, uncertainty and decisions in plain language. Keep the work reproducible behind the scenes | Set only `guidance: concise` and `code: hide`. Leave absent style and engine keys absent |
| Customize | Change any one choice or walk through the options | start from current settings |

Profiles are shortcuts. Apply individual exceptions last. Save the resulting choices, never a competing profile label. "Fast" may mean a short conversation, not faster computation. Clarify only if it matters. With no preference, preserve existing behavior and default to readable tidyverse table work. Never change an estimator, hide a limitation or decide a consequential unresolved question on the strength of a profile.

For customization or a concrete environment need, [offer the relevant choices](references/options.md). Allow direct changes in ordinary language at any time. For example, “Keep explaining each step, but use base R for tables in this study.” For an explicit reset, remove only the chosen override and explain what will apply instead.

## Save the outcome

For an actual setup, propose a short `RESEARCH.md` and one pointer in `AGENTS.md` by default. Explain which will be created or amended and who could see them. In Git offer **shared** (recommended for team decisions), **local only** or **skip saving**. Outside Git, offer ordinary project files without initializing Git. Bundle this choice with intake when possible. A request for advice or a preview alone leaves files untouched.

Before writing, [follow the file and update rules](references/project-files.md). Use confirmed choices. If scope remains unclear, show the proposed change and ask before writing. Offer to refine noisy or conflicting agent instructions separately. Never perform that cleanup implicitly.

Finish with what was saved and where, one meaningful open decision if any, and the next useful action. Continue any authorized work. For a substantive design decision use `r-analysis-planning` if available. For environment recovery or collaborator reruns use `r-research-project-handoff` if available. Neither requires onboarding.
