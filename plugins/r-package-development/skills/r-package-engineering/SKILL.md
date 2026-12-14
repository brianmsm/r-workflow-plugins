---
name: r-package-engineering
description: Use when creating, maintaining or contributing to an R package. Decide what to export, how to share code or choose classes and dependencies, document and test installed behavior, or prepare a release for CRAN or another channel.
---

# R Package Engineering

## Establish the scope

- **New package.** Identify the users, the task they repeat and how they will install it. Write one intended call with its expected result. Propose a concise scope with one non-goal. Ask only about unresolved choices that change the API, audience or distribution. Sketch a minimal roadmap around that call, a documented and tested first release, and features to defer until demand is clear. Keep one-off study decisions and displays in the analysis. If a package is warranted, check the name and license, then start with `usethis::create_package(path, open = FALSE)` and work from the new root.
- **Existing package or contribution.** Read contribution instructions, relevant issues, `DESCRIPTION`, `NAMESPACE`, nearby code, help, tests and CI. Trace callers and reproduce the current behavior. Follow local naming, file layout, class system, tooling and supported R versions. For an upstream patch, keep the diff focused and explain the user-visible effect and checks in the proposed contribution. Discuss a broad API redesign with maintainers before implementing it.

## Design the public result

Decide what users should see immediately, what they may inspect later and what code needs to extract. Keep estimation independent of rounding and layout. For a new call check [public arguments](references/result-interfaces.md#public-arguments). For an extractor check [result fields and generics](references/result-interfaces.md#separate-estimation-from-communication) and [method registration](references/result-interfaces.md#optional-extension-to-the-worked-package). Use [profiling and compiled code](references/performance-and-native-code.md) when latency, memory, vectorization or native integration is in scope.

## Locate the behavior

Keep a short calculation local when only one caller needs it. Extract an internal helper when it names a meaningful operation, isolates a difficult invariant or keeps callers consistent. Prefer explicit inputs, named intermediate results and short branches. Put related functions together and comment on decisions a maintainer might otherwise undo. Avoid hiding different scientific choices behind a growing list of flags.

For example, `model_fit()` and `compare()` can share a convergence check while only `compare()` checks whether both fits used the same observations. See the [executable example](references/worked-package.md#sharing-a-convergence-check). Export a helper only when users have an independent reason to call it and the package can support its contract. Preserve names, defaults, classes, missingness and meaningful conditions. Assess downstream impact and document migration or staged deprecation for breaking changes. [R Packages on lifecycle](https://r-pkgs.org/lifecycle.html)

### Would dispatch improve the interface?

Keep a scalar or table simple. When users need `print()`, `coef()` or `predict()` for a new fit, consider an S3 class with a validating constructor and registered methods. Extend existing S4 classes and generics where clients rely on formal slots, validity or dispatch on several arguments. For a new hierarchy requiring validated properties and multiple dispatch, weigh S7's integration with the target generics and supported environments. Choose R6 when callers deliberately share mutable state, such as a connection pool. Document aliasing and cleanup there. Test dispatch after installation with only the namespace loaded. [Advanced R](https://adv-r.hadley.nz/oo.html), [S7](https://rconsortium.github.io/S7/articles/S7.html), [S7 method registration in packages](https://rconsortium.github.io/S7/articles/packages.html)

### Who will maintain reused code?

- Prefer an upstream public API for evolving algorithms and fixes. Use documented accessors such as `stats::coef(fit)` and select terms by name. Importing a single symbol limits namespace exposure but still requires the dependency. Weigh installation cost, transitive dependencies, portability and update obligations. Declare required packages with `usethis::use_package("pkg")` in Imports and qualify calls or import specific names. Use `type = "Suggests"` for test-only or optional functionality. At an optional feature's entry point, handle a missing package with `requireNamespace()` and test that path. [R Packages on dependencies](https://r-pkgs.org/dependencies-in-practice.html)
- Consider copying a small, stable utility when the dependency cost outweighs maintaining the copy. Verify redistribution and license compatibility first. Preserve attribution, notices, source revision and local changes, and plan tests and upstream reviews. For files explicitly designed for reuse, [`usethis::use_standalone(repo_spec, file, ref = revision)`](https://usethis.r-lib.org/reference/use_standalone.html) can also fetch companion files and modify Imports. It overwrites same-named standalone files. Check the target paths and preserve any local edits before running it, then inspect the full diff. If rights are unclear, avoid copying.

## Develop and verify

- For a new testthat project, initialize with `usethis::use_testthat(edition = 3)`. Use `usethis::use_r("median-observed")` and `usethis::use_test("median-observed")` for matching files. Iterate with `devtools::load_all()` and `devtools::test(filter = "median-observed")`. Reproduce a bug with a failing test first when feasible. Cover a known result and relevant boundaries with deterministic fixtures. Restore changed options, files, environment and RNG state. [R Packages workflow](https://r-pkgs.org/whole-game.html)
- Validate inputs at the public boundary. Document outputs, units, missingness, diagnostics and side effects with runnable synthetic or redistributable examples. For roxygen2, edit source comments, run `devtools::document()` and inspect generated help and [namespace directives](https://roxygen2.r-lib.org/articles/namespace.html).
- Run the full suite and `devtools::check()` or the project's equivalent. Source loading can expose internals and files absent after installation. Exercise the installed API in a fresh process without relying on attached packages or a particular working directory. See the [worked package](references/worked-package.md) and [tarball, CI, pkgdown and release checks](references/build-and-release.md).
