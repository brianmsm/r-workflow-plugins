# R Research Projects

**Release 0.1.0** · `r-research-projects-v0.1.0`

Three independent skills in source. The published release includes planning and handoff. Project setup is available in the development checkout.

| Skill | Use it to |
| --- | --- |
| [`r-research-init`](skills/r-research-init/SKILL.md) | Start a study, choose how to collaborate or update just one preference. |
| [`r-analysis-planning`](skills/r-analysis-planning/SKILL.md) | Turn study questions, design and available measurements into defined targets, feasible analyses and a record of unresolved decisions. |
| [`r-research-project-handoff`](skills/r-research-project-handoff/SKILL.md) | Document inputs, execution order, environment and expected results, or adopt or restore a project library with `renv`. |

Use specialist skills for model-specific decisions, complex sampling, missing data or measurement. Keep the project's interactive scripts and use its existing environment and publishing conventions. A plan or handoff can be useful with individually sourced scripts and a short README.

## Start or adjust a project

Ask “Help me start a study of workshop attendance. Walk me through decisions, but use base R for tables.” Choose guided work, efficient code, results only or custom settings. You can skip the interview, mix choices or change one later. For example, “From now on, show code only when I ask. Keep this preference local.”

The agent can write a short `RESEARCH.md` and link to it from your project's instructions. The [file guide](skills/r-research-init/references/project-files.md) shows the optional machine-readable settings and how local overrides work. A personal file named `RESEARCH.local.md` needs Git exclusion before it can be treated as local in a repository. The name alone provides no privacy.

Ask about [environment options](skills/r-research-init/references/options.md) when collaboration, package versions, system dependencies or live R objects matter. Setup does not require Git, a container, an editor integration or a particular R package.

## Check what you need before analysis

Once you choose an analysis, setup can [check relevant skills and R packages](skills/r-research-init/references/options.md#check-the-next-analysis). If the method is undecided, leave that check for the next step. To resume, ask “Use `r-research-init` to check what we need for the analysis in our study brief.”

Choose which missing plugins or packages to install, or skip both. By default, the agent passes only package names to `install.packages()`, preserving your configured repositories and library settings. An existing managed environment such as `renv` keeps its own library and version policy.

## Choose where to use R Analytic Core

Ask “Use R Analytic Core for this project.” Setup suggests the current app's [active instruction file](skills/r-research-init/references/project-files.md#choose-instruction-files). You can name other apps in the same request. The rule asks agents to consult `r-analytic-coding-principles` when available for analytical and teaching R code, including R chunks in documents. It works independently of the study brief and table style.

For personal use, name the clients you want, for example “Use `r-research-init` to preview a Core reminder across my projects in Codex and Claude Code.” You can also keep your current rules or ask for Core manually. To undo a reminder, specify which one to remove. A local study preference stays in that study.

The [instruction file guide](skills/r-research-init/references/project-files.md#activate-core) covers existing rules, overrides and Claude imports. Saving a reminder installs neither Core nor hooks. Check it in a fresh session with the skill available.

## Local development

Use a separate local-path Codex marketplace as described in the [repository agent setup](../../docs/agent-setup.md), or load the plugin directly in Claude Code from the repository root.

```bash
claude --plugin-dir ./plugins/r-research-projects
```

With the development source loaded, use `$r-research-projects:r-research-init` in Codex or `/r-research-projects:r-research-init` in Claude Code. Natural-language discovery depends on the host. For planning or handoff alone ask “Map these study questions and measurements to an analysis plan” or “Write the handoff so a collaborator can rerun this R project.”

## Verification

Run `Rscript --vanilla tests/research-projects.R` from the repository root with `tibble`, `renv` and `jsonlite` installed. The test replays the synthetic planning example, then restores `jsonlite` from a temporary cache seeded from the local installation and reproduces the example artifact in a separate project and R process. A separate Linux run used an empty recipient cache and a public repository to bootstrap `renv` 1.3.1 and build `jsonlite` 2.0.0 from source with R 4.6.2. Other operating systems and native agent behavior require separate verification.

See the [changelog](CHANGELOG.md) for development changes.
