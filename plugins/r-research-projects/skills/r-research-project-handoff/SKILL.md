---
name: r-research-project-handoff
description: Prepare or verify a reproducible handoff of an R research project, including inputs, script order, companion software and expected results. Use for collaborator reruns or when setting up, diagnosing, or restoring a project library with renv.
---

# Hand off a research project

Identify what the recipient needs to reproduce and what they can access. Inspect the project's existing entry points, relative paths, startup files and dependency management before changing them. For a small interactive project, a README and the existing scripts may be sufficient.

If a shared study brief exists, link to it for agreed decisions. Exclude personal overrides such as `RESEARCH.local.md` from the handoff and check that reproduction works without them.

- Record the code revision or archive identifier, project root, input versions and how to obtain each input. Give approved access instructions, expected names and schema for restricted inputs. Keep credentials, private records and identifiable derived outputs out of the shared copy. Label public or synthetic substitutes and state which outputs they verify.
- Give the order to open or source files from a fresh session, which steps are optional, and where outputs appear. Test the intended way of viewing results. Bare expressions display interactively but ordinary `source()` may leave them unseen. For a requested console replay, try `source("analysis.R", print.eval = TRUE)` in the handoff instructions. Keep substantive transformations, exclusions, sample counts and model diagnostics next to the research decisions they support. Use the existing layout and keep environment setup out of analytical scripts.
- Record the required R version, the platform on which the work was verified, and relevant system libraries, external executables, repositories, credentials setup and versioned services. For stochastic results, record the seed and RNG or parallel settings when they can affect the result. A project can use its existing environment manager or a tested set of dependency instructions.
- For a `renv` project, use `renv::restore()` when recreating the recorded library and `renv::snapshot()` when intentionally capturing a verified library. Preserve existing startup behavior and the supplied lockfile when reproducing. Review package sources and local or dynamic dependencies before adopting `renv` or updating a lockfile.
- Verify the promised unit in an authorized copy with the intended startup settings. Run a continuous sequence together from a fresh session. Test each independently resumable stage in a fresh process with only the inputs available to its recipient. Compare a meaningful result, its denominator and any required diagnostics or artifacts to the expected values. State which inputs, dependency sources, platforms and outputs were exercised. Keep incidental checks in verification code or notes.

For a lockfile discrepancy, [choose the action from the project state](references/renv-handoff.md#choose-the-action-from-the-project-state). Test the [recipient instructions](references/renv-handoff.md#minimal-analysis-and-readme-excerpt) in a fresh copy. On failure, [diagnose before changing versions](references/renv-handoff.md#troubleshoot-before-changing-the-environment).
