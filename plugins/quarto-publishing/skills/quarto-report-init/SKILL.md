---
name: quarto-report-init
description: Guide setup of a new Quarto report, including any style skill the user requests for it, or manage editorial preferences for reports. Use for choosing audience, purpose, evidence and delivery. Skip direct drafting with a clear brief, routine edits, project YAML and study setup.
---

# Start a Quarto report

For a preference change alone, go straight to [the requested change](#remember-only-what-was-requested).

## Agree on a brief

Use the request, brief (including `RESEARCH.md` when present), templates and output settings. Respect binding requirements and flag conflicts. For open choices, prefer explicit instructions for this report, then applicable series or project agreements, personal defaults and finally general guidance. In `research-settings-v1`, `guidance` and `code` govern chat replies only. Choose document depth and code visibility from the report brief.

Skip intake for revisions and clear briefs. If the user delegates choices, state reasonable defaults and proceed.

### Optional style skill

Only use an additional style skill when the user explicitly requests it for this report or has expressly selected it for a scope that includes this report. Otherwise skip this step silently. An institution, a template or an installed skill alone does not select a style.

Read the requested skill before proposing choices. A clear description such as “use my foundation's style skill” is enough if it identifies one match. If missing or ambiguous, ask for the skill or clarification before substituting anything. Apply its conventions within the requested scope. Selecting a style alone does not authorize downloads, installations or script execution. Keep the reader profile for open decisions and flag conflicts with required content or delivery.

### Guided choices

**“Help me set up a report” starts a conversation.** When the user wants guidance or a consequential choice remains open, ask only what is missing in one short round in the user's language. Give a few distinct options grounded in the topic. Explain what each lets the reader do. Recommend a provisional choice without assuming the audience or available data. Make it easy to accept, customize or answer freely. End with the choices and wait for the reply before creating files or rendering. Keep setup instructions, YAML and outlines out of the reply unless requested.

- **Reader and purpose.** Distinguish deciding, assessing a study, doing both or auditing the analysis as relevant. For a mixed audience, explain how the main text will cover the essential methods, evidence and limitations for both readers. A short decision summary can lead. Reserve appendices for supporting detail.
- **Delivery.** If it affects the work, offer a reading format such as HTML, editable Word or fixed-layout PDF. Respect required templates and multiple targets.
- **Customize on request.** Offer control over emphasis, evidence sources, code visibility, supporting detail and visual conventions. Keep settled choices.

Once the brief is clear, proceed with any requested draft using `quarto-report-design` when available. Setup alone ends with the agreed brief.

## Remember only what was requested

Apply choices to **this report** by default. Use a stated scope. If the user asks to remember a choice without specifying where it applies, ask before writing anything. Offer this report, a series or project, or their reports across projects. Preview the destination and who it affects if either is unclear.

Save a style skill only on explicit request. Record its stable name and scope in the agreed brief or instructions. Leave its contents and local paths out.

- **Series or project.** Update the agreed brief (such as `RESEARCH.md`) in plain language. Name the reports it covers. Keep private exceptions out of shared files.
- **Across projects.** Use the selected client's personal instructions only with explicit approval of the destination and reach. Check for links shared with other clients. If uncertain, show the proposed wording and wait. Keep project details out.
- **Change or reset.** Edit only the selected preference at its original scope. Preserve other prose, settings and existing reports. Say what now applies.

A reader profile requires neither a study setup nor a Quarto build profile. Keep editorial preferences out of `research-settings-v1` and `_quarto.yml`. If available, use `r-research-init` for private project storage or client-specific instruction file checks.
