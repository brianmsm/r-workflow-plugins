# R Research Projects

**Release 0.1.0** · `r-research-projects-v0.1.0`

Two skills for planning an analysis and handing an R project to another researcher. Either skill can be used independently.

| Skill | Use it to |
| --- | --- |
| [`r-analysis-planning`](skills/r-analysis-planning/SKILL.md) | Turn study questions, design and available measurements into defined targets, feasible analyses and a record of unresolved decisions. |
| [`r-research-project-handoff`](skills/r-research-project-handoff/SKILL.md) | Document inputs, execution order, environment and expected results, or adopt or restore a project library with `renv`. |

Use specialist skills for model-specific decisions, complex sampling, missing data or measurement. Keep the project's interactive scripts and use its existing environment and publishing conventions. A plan or handoff can be useful with individually sourced scripts and a short README.

## Local development

Use a separate local-path Codex marketplace as described in the [repository agent setup](../../docs/agent-setup.md), or load the plugin directly in Claude Code from the repository root.

```bash
claude --plugin-dir ./plugins/r-research-projects
```

Ask for either capability in the task or invoke its skill explicitly when the host supports it. For example, “Map these study questions and measurements to an analysis plan” or “Write the handoff so a collaborator can rerun this R project.”

## Verification

Run `Rscript --vanilla tests/research-projects.R` from the repository root with `renv` and `jsonlite` installed. The test replays the synthetic planning example, then restores `jsonlite` from a temporary cache seeded from the local installation and reproduces the example artifact in a separate project and R process. A separate Linux run used an empty recipient cache and a public repository to bootstrap `renv` 1.3.1 and build `jsonlite` 2.0.0 from source with R 4.6.2. Other operating systems and native agent behavior require separate verification.

See the [changelog](CHANGELOG.md) for development changes.
