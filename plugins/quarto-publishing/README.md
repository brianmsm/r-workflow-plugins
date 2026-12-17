# Quarto Publishing

`quarto-publishing` is a Quarto-first, engine-aware plugin for publishing workflows.

Its scope includes Quarto documents, analytical reports, websites, books, manuscripts, revealjs slides, `_quarto.yml` configuration, render troubleshooting, and reproducible publishing workflows that may use R/knitr, Python/Jupyter, Julia, or prose-only Quarto documents.

Because this plugin lives in `r-workflow-plugins`, examples may emphasize R/knitr. The skills should still avoid assuming R when the user's files or project configuration indicate Python, Julia, Jupyter, or prose-only authoring.

This plugin is not focused on classic R Markdown. R Markdown should appear only when migrating to Quarto, comparing behavior, or maintaining interoperability with Quarto projects.

**Agent plugin version:** `0.2.8` in the Codex and Claude manifests. Public distribution uses the independent `quarto-publishing-v0.2.8` tag and marketplace pins, not the version field alone. Six skills remain implemented, including conditional pedagogical and presentation-design references; the architecture's additional proposals are not automatically available. Reveal.js motion belongs to format configuration, not Bento.

## Start a report

For guided setup, ask your agent in your own language.

> Help me set up a Quarto report about course completion. Recommend a reader profile and delivery format. Let me customize the choices before drafting.

If you already know the audience and deliverable, ask directly.

> Use the study results to draft an HTML report for the research committee and the director. Keep the methods and uncertainty visible. Send me a short reply.

The [report design skill](skills/quarto-report-design/SKILL.md#start-a-report) uses existing decisions and asks only about consequential gaps. The choices apply to this report. You can also ask to reuse them for a series. A standalone report needs no study setup.

## Implemented Structure

- `.codex-plugin/plugin.json`: Codex plugin manifest.
- `.claude-plugin/plugin.json`: Claude Code plugin manifest.
- `assets/`: Codex interface icon and logo assets.
- `docs/architecture.md`: intended mature architecture for the plugin.
- `docs/roadmap.md`: staged plan for growing toward the intended architecture.
- `docs/teaching-design-validation-cases.md`: positive and boundary scenarios for assessing teaching-design behavior.
- `skills/quarto-authoring-core/SKILL.md`: Quarto `.qmd` authoring and review skill.
- `skills/quarto-project-configuration/SKILL.md`: Quarto project configuration review skill.
- `skills/quarto-format-configuration/SKILL.md`: Quarto output format configuration review skill.
- `skills/quarto-report-design/SKILL.md`: Quarto report structure, scientific presentations and pedagogical design across delivery formats.
- `skills/quarto-computation-performance/SKILL.md`: Quarto computation, cache, freeze, and long-render strategy skill.
- `skills/quarto-render-troubleshooting/SKILL.md`: Quarto render failure and output verification troubleshooting skill.
- `skills/*/agents/openai.yaml`: OpenAI-facing skill metadata.

The plugin remains under active development. New skills, scripts, and templates should be introduced only when repeated use and testing justify them.

For the intended mature architecture of this plugin, see [`docs/architecture.md`](docs/architecture.md).
For the staged implementation plan, see [`docs/roadmap.md`](docs/roadmap.md).
