---
name: r-analysis-planning
description: Translate study questions and available designs or measurements into a defensible analysis plan. Use when defining targets, evaluating feasibility, or documenting analysis decisions before or during a research project.
---

# Plan an analysis from the research question

Use the protocol, existing study brief (such as `RESEARCH.md`) and data dictionary to identify the comparison the observed sample can support. State any gap between the intended population and those observed. Resolve conflicts with the protocol before changing the target. A request for an analysis plan alone needs no setup interview.

## Specify the question and target

- Identify the intended claim. Description needs a defined population and quantity. Association needs a defined contrast and any conditioning variables. Prediction needs a prediction time, horizon, intended use and validation design. A causal effect needs an intervention or exposure strategy, its comparator, time zero, follow-up, and assumptions that would identify the contrast. Ask about ambiguous language such as “impact” when the interpretation changes the study.
- State the target population, eligibility, observation and analysis units, outcome definition and time window. State the contrast, scale, and aggregation or adjustment when applicable. Distinguish the target from its estimator and the eligible population from the records available for analysis.
- Check whether the available design supports the target. Look for clustering, repeated measures, sampling weights, selective observation, incomplete coverage, measurement limits and inadequate support for the proposed comparison. For causal work, spell out temporality, how confounding and selection are addressed and where identification assumptions remain unverified.
- For prediction, split by the unit or time at which the model must generalize. Learn preprocessing from each training set and apply it unchanged to held-out cases. When estimating final performance by resampling, tune within each outer training set. Otherwise evaluate the tuned model on untouched data.
- For validation on new data, specify what stays fixed and what is re-estimated. Data used to select a model or threshold, refit parameters or recalibrate predictions cannot independently validate the resulting rule.
- For data-derived groups, applying a fixed assignment rule shows how it classifies new cases. To check whether groups recur, compare profiles from separate fits on a common scale or test their equivalence in a joint model. Similar group sizes or matching labels alone cannot establish recurrence.

## Record the analysis decisions that matter

- Map each question to the corresponding result, analysis sample and candidate estimator. Make missingness, exclusions, uncertainty and important diagnostics explicit. Choose sensitivity analyses that challenge a named assumption or decision. Define any primary family of comparisons and its multiplicity handling when relevant.
- Mark what was prespecified, what changed or was added after seeing outcomes, and what remains pending. Record what was known at the time and the reason and consequence of any deviation. When a pending choice would change the target or primary analysis, finish independent planning or authorized checks and leave the dependent choice open.
- State what would make a planned result infeasible and what narrower question could still be answered. Keep concrete handoffs to specialist methods when needed. A short plan, table or annotated script can capture these decisions in the project's existing format.

When an agreed plan moves to execution, use the readiness check in `r-research-init` if available, without repeating setup. For a planning-only handoff, leave one action in the plan such as “Before fitting, check the CFA skill and load lavaan in the analysis environment.” Report temporary gaps in chat. Keep local inventories, library paths and permissions out of the plan. Planning alone never authorizes installation.

Read [the worked example](references/question-to-analysis.md) when a user needs to see how the question changes the target, analysis and diagnostic evidence.
