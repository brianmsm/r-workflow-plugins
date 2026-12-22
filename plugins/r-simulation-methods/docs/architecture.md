# Architecture

## Workflow Responsibilities

The synthetic-data skill generates a teaching dataset or fixture whose intended properties can be inspected. The power-analysis skill translates an inferential goal into a sample-size decision using analytical or Monte Carlo calculations. The design skill turns a simulation question into an implementable ADEMP protocol. The execution/evaluation skill applies the protocol and preserves the mapping from attempts to method outcomes and performance summaries. Each skill can be used independently where the task calls for it.

A one-page design or one debugged replication does not require a new project framework. There is no mandatory router, custom statistical package, universal estimator wrapper or orchestration dependency.

| Resource | Responsibility |
| --- | --- |
| Synthetic data | Population and sample targets, conditional generation and verification of final data |
| Power analysis | Sample-size justification, design sensitivity, interval precision, model-specific power and one-dimensional sample-size search |
| Design SKILL.md | Define the experiment, required scientific choices and handoff |
| Design precision reference | ADEMP detail, fixed versus re-sampled truth, replication planning and benchmarks |
| Execution SKILL.md | Pilot, preserve outcomes, inspect diagnostics, reproduce and report |
| Workflow reference | Native SimDesign calls, condition-specific callbacks and a small shared execution example |
| Failure/performance reference | Eligibility, denominator definitions, MCSE and edge cases |
| RNG/storage reference | Seed mapping, replay, disk recovery, re-summary and local workers |
| Batch reference | One plan for Slurm and offline jobs, with task identity and recovery checks |
| External program reference | Separate process, output parsing and method eligibility inside a replication |
| Synthetic R asset | One editable, complete original study with known targets |
| Targeted validation scripts | Execute reference examples and check scientific targets, denominators and engine behavior |
| Validation document | Sanitized evidence, tested versions, behavioral sample and limits |

SKILL.md entry points remain short; references load when their specific decision arises. The asset is an example to adapt, not an executable dependency of every simulation task. No folders exist for deferred methods.

## Scientific Data Flow

The condition table defines the DGP settings. Fixed population quantities pass through `fixed_objects`. Each generated dataset is analyzed once by the specified methods. Raw records preserve the outcome of each attempt, including unavailable estimates and intervals. Summaries declare which records contribute to each statistic.

The starter uses a single OLS fit and two interval constructions. This keeps the comparison paired and the native model visible. It evaluates natural rank failure without pretending OLS has an iterative convergence status. Expected failures are retained; unexpected engine errors stop the strict run.

The latent-association power example illustrates model-specific convergence, admissibility and test eligibility with continuous indicators. Extending an experiment to a different estimator, parameter, or hypothesis requires its own scientific checks. A finite coefficient alone cannot establish eligibility.

## Composition and Distribution

Use applied or psychometric expertise when the scientific method needs it. Use the optional research-coding core for code organization and publishing expertise for document rendering. This plugin does not depend on another plugin's installation or copy its policy.

The plugin directory remains the distribution/versioning unit with `.codex-plugin/plugin.json`, `.claude-plugin/plugin.json` and `.antigravity-plugin/plugin.json` adapters. They record the latest released version and follow the independent tag/catalog process. The plugin introduces no MCP server or statistical package installation.

The starter writes to the ignored plugin `output/` directory. Recovery and batch tests use temporary directories. Public evidence consists of new code, formulas, test procedures and summarized numerical results. Private source scripts, templates, identifiers and data are not part of the plugin.
