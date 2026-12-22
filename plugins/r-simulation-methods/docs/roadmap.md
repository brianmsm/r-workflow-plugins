# Roadmap

This is an incremental capability map, not a release announcement.

## Implemented Initial Slice

- ADEMP protocol and meaningful condition grids.
- Fixed versus condition-specific or replicate-varying truth.
- Replication planning from Monte Carlo precision.
- One small complete serial SimDesign experiment with explicit failure retention.
- Bias, empirical/model uncertainty, RMSE, conditional coverage, joint available-and-covering rates and paired coverage differences.
- Attempt, estimate, SE and interval denominators; Monte Carlo SE and boundary cases.
- Native engine diagnostics, strict unexpected-error handling, RDS traceability and successful/failed replication replay.
- A bounded two-worker PSOCK check after serial validation, with actual backend limits documented.
- Concise task entry points, conditional references and one original synthetic asset.

The first study is an implementation and validation example. A substantive simulation requires a domain-specific DGP, estimator assumptions and a sufficient precision budget.

## Synthetic data and planning

- Reproducible teaching data and fixtures for mixed variables, exact and random moments, and ordinal latent indicators.
- Precision and power planning, with a two-sample t benchmark, a known-SD interval and a pilot for one latent association.

## Advanced SimDesign execution

- Use the execution skill for conditional callbacks, preparation state, disk-backed re-summary, recovery between completed rows and task-level replay. A shared array example covers manual and Slurm IDs. The external process example uses Rscript.
- Use the power skill for a one-dimensional `SimSolve()` search. Check feasible sizes independently against the target.
- The [validation record](validation.md) separates local tests from operations that require the target environment.

## Next Extensions Only When Needed

| Extension | Evidence needed before claiming support |
| --- | --- |
| Additional domain estimators or parallel callback lists | Known truth, convergence/admissibility rules, stable raw records and paired comparisons on the target backend |
| rsimsum summaries | Installed-version verification, count/interval semantics and agreement with transparent calculations |
| Recovery within a partially written row | Determine the last valid record, preserve streams and rule out dropped or duplicated attempts |
| Additional local backends or worker counts | Same-backend repetition, worker exports, stream behavior and requested cross-backend guarantees |
| Other adaptive searches or nested simulation | Correct stopping rule, estimand and uncertainty accounting for dependence |
| Slurm deployment and physical transfers | Real scheduler and worker environments, file transfer, relaunch and reconciliation on target machines |
| Mplus or CmdStan execution | Available engine, compatible model and parser, known success and failure, validated diagnostics and seed replay |
