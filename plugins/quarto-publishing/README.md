# Quarto Publishing

`quarto-publishing` is a Quarto-first, engine-aware plugin for publishing workflows.

Its scope includes Quarto documents, analytical reports, websites, books, manuscripts, revealjs slides, `_quarto.yml` configuration, render troubleshooting, and reproducible publishing workflows that may use R/knitr, Python/Jupyter, Julia, or prose-only Quarto documents.

Because this plugin lives in `r-workflow-plugins`, examples may emphasize R/knitr. The skills should still avoid assuming R when the user's files or project configuration indicate Python, Julia, Jupyter, or prose-only authoring.

This plugin is not focused on classic R Markdown. R Markdown should appear only when migrating to Quarto, comparing behavior, or maintaining interoperability with Quarto projects.

The Codex and Claude manifests specify version `0.4.0`. Both marketplaces pin [`quarto-publishing-v0.4.0`](https://github.com/brianmsm/r-workflow-plugins/tree/quarto-publishing-v0.4.0/plugins/quarto-publishing). The seven skills include guided report setup. Reveal.js motion belongs to format configuration.

## Start a report

Ask for [guided setup](skills/quarto-report-init/SKILL.md) in your own language.

> Help me set up a Quarto report about course completion. Recommend a reader profile and delivery format. Let me customize the choices before drafting.

In Codex, type `$` and select **Quarto Report Init**. For an explicit text invocation, use `$quarto-publishing:quarto-report-init` with the plugin or `$quarto-report-init` with a standalone skill. If both appear, select the intended copy.

Choices apply to this report by default. To reuse a preference, specify its scope.

> Save this in `RESEARCH.md` for monthly reports only. Open with a recommendation for the director and keep the methods and limitations in the body.

You can change or reset one preference without repeating setup. For a personal default across projects, confirm the client and where to save it. A standalone report needs no study setup.

To combine a reader profile with an installed style skill, ask for it explicitly. Naming the recipient alone leaves the usual setup unchanged.

> Help me set up a report for researchers and directors. Use my foundation's style skill for headings and captions only. Keep the report in HTML.

The choice applies to this report. If you ask to reuse the skill, the agent records its name and scope. Collaborators need access to the skill itself.

If you already know the audience and deliverable, ask directly.

> Use the study results to draft an HTML report for the research committee and the director. Keep the methods and uncertainty visible. Send me a short reply.

The [report design skill](skills/quarto-report-design/SKILL.md) applies the brief when drafting or revising. A short chat reply can accompany a detailed report.

## Websites and interactive HTML

> Turn this report into a site with an overview and separate results pages. Keep the existing chart filters and check that readers can open the extracted ZIP without a server.

Use [project configuration](skills/quarto-project-configuration/references/websites.md) for native navigation, shared content and links across pages. Use [format configuration](skills/quarto-format-configuration/references/html-components.md) for controls, themes and JavaScript in a site or a standalone report. [Check the result](skills/quarto-render-troubleshooting/references/render-troubleshooting.md#websites-and-interactive-reports) in each requested medium, including a return trip from a detail page.

## Implemented Structure

- `.codex-plugin/plugin.json`: Codex plugin manifest.
- `.claude-plugin/plugin.json`: Claude Code plugin manifest.
- `assets/`: Codex interface icon and logo assets.
- `docs/architecture.md`: intended mature architecture for the plugin.
- `docs/roadmap.md`: staged plan for growing toward the intended architecture.
- `docs/teaching-design-validation-cases.md`: positive and boundary scenarios for assessing teaching-design behavior.
- `skills/quarto-authoring-core/SKILL.md`: Quarto `.qmd` authoring and review skill.
- `skills/quarto-project-configuration/SKILL.md` for shared project configuration and website navigation.
- `skills/quarto-format-configuration/SKILL.md` for output formats, themes and HTML components.
- `skills/quarto-report-init/SKILL.md` for guided setup and editorial preferences.
- `skills/quarto-report-design/SKILL.md`: Quarto report structure, scientific presentations and pedagogical design across delivery formats.
- `skills/quarto-computation-performance/SKILL.md`: Quarto computation, cache, freeze, and long-render strategy skill.
- `skills/quarto-render-troubleshooting/SKILL.md`: Quarto render failure and output verification troubleshooting skill.
- `skills/*/agents/openai.yaml`: OpenAI-facing skill metadata.

The plugin remains under active development. New skills, scripts, and templates should be introduced only when repeated use and testing justify them.

For the intended mature architecture of this plugin, see [`docs/architecture.md`](docs/architecture.md).
For the staged implementation plan, see [`docs/roadmap.md`](docs/roadmap.md).
